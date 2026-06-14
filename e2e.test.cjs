// 全機能E2E: 実ブラウザ操作・コンソールエラー・横スクロール検出・スクショ。
const { chromium } = require("playwright");
const fs = require("fs");
const BASE = "http://localhost:8080/";
const DIR = ".test-shots";

(async () => {
  fs.rmSync(DIR, { recursive: true, force: true }); fs.mkdirSync(DIR, { recursive: true });
  const browser = await chromium.launch();
  const issues = [], errors = [], shots = [];
  let n = 0;

  async function run(viewport, label, fn) {
    const ctx = await browser.newContext({ viewport, deviceScaleFactor: 2 });
    const page = await ctx.newPage();
    page.on("console", m => { if (m.type() === "error") errors.push("["+label+"] console.error: " + m.text()); });
    page.on("pageerror", e => errors.push("["+label+"] pageerror: " + e.message));
    async function shot(name) { n++; const f = DIR + "/" + String(n).padStart(2, "0") + "-" + name + ".png"; await page.screenshot({ path: f }); shots.push(f); }
    async function ovf(tag) {
      const o = await page.evaluate(() => { const p = document.getElementById("phone"); return { pw: document.documentElement.scrollWidth, iw: window.innerWidth, sw: p ? p.scrollWidth : 0, cw: p ? p.clientWidth : 0 }; });
      if (o.pw > o.iw + 1) issues.push(tag + ": PAGE x-overflow " + o.pw + ">" + o.iw);
      if (o.sw > o.cw + 1) issues.push(tag + ": #phone x-overflow " + o.sw + ">" + o.cw);
    }
    try { await fn(page, shot, ovf); } catch (e) { issues.push("["+label+"] FLOW ERROR: " + e.message); await shot("ERROR-"+label); }
    await ctx.close();
  }

  // ---------- 1) 標準フロー (iPhone相当 390x844) ----------
  await run({ width: 390, height: 844 }, "main", async (page, shot, ovf) => {
    await page.goto(BASE, { waitUntil: "load" });
    // 初回: 名前/キャラ
    await page.waitForSelector(".charpick", { timeout: 8000 });
    await shot("01name"); await ovf("name");
    await page.locator(".charpick").nth(1).click();
    await page.fill("#nm", "テスト太郎");
    await page.click("#go");
    // 遊び方
    await page.waitForSelector(".dots", { timeout: 5000 });
    await shot("02howto"); await ovf("howto");
    for (let i = 0; i < 3; i++) { await page.click("#next"); await page.waitForTimeout(120); }
    await shot("03howto-last");
    await page.click("#next"); // start
    // ホーム
    await page.waitForSelector(".logo", { timeout: 5000 });
    await shot("04home"); await ovf("home");

    const reset = async () => { await page.evaluate(() => window.Home && window.Home()); await page.waitForSelector(".logo", { timeout: 4000 }); };
    async function visit(label, clickSel, expectSel) {
      try { await page.click(clickSel); await page.waitForSelector(expectSel, { timeout: 4000 }); await shot(label); await ovf(label); }
      catch (e) { issues.push("BUTTON " + label + " (" + clickSel + "): " + e.message); }
      await reset();
    }
    await visit("05help", "#help", ".dots");
    await visit("06region", "#region", "#c");
    await visit("07closet", "#closet", "#species");
    await visit("08collection", "#coll", ".scrollY");
    await visit("09ranking", "#rank", ".tabs");
    await visit("10lang", "#lang", ".langgrid");

    // ランキング: 全スコープタブ
    await page.click("#rank"); await page.waitForSelector(".tabs");
    const tabs = await page.$$(".tab");
    for (let i = 0; i < tabs.length; i++) { await tabs[i].click(); await page.waitForTimeout(120); }
    await shot("11ranking-tabs"); await ovf("ranking-tabs"); await reset();

    // 地域カスケード
    await page.click("#region"); await page.waitForSelector("#c");
    await page.selectOption("#c", "JP");
    await page.selectOption("#p", "神奈川県"); await page.waitForTimeout(150);
    const cityOpts = await page.$$eval("#ci option", os => os.map(o => o.textContent));
    if (!cityOpts.some(c => c.includes("横浜市"))) issues.push("REGION: 神奈川県 city list missing 横浜市 -> " + cityOpts.join(","));
    await page.selectOption("#ci", "横浜市"); await page.waitForTimeout(150);
    const wardSel = await page.$("#w");
    const wardIsSelect = wardSel ? await page.evaluate(el => el.tagName, wardSel) : null;
    if (wardIsSelect !== "SELECT") issues.push("REGION: 横浜市 ward control is not a dropdown (" + wardIsSelect + ")");
    else { const wopts = await page.$$eval("#w option", os => os.map(o => o.textContent)); if (!wopts.some(w => w.includes("港北区"))) issues.push("REGION: 横浜市 wards missing 港北区 -> " + wopts.join(",")); }
    await shot("12region-cascade"); await ovf("region-cascade");
    await page.click("#save"); await page.waitForSelector(".logo");

    // 着せ替え: 折りたたみ
    await page.click("#closet"); await page.waitForSelector("#species");
    await ovf("closet-collapsed");
    const moreBtns = await page.$$(".scrollY .btn.ghost");
    // 最初の「もっと見る」を押す
    let pressedMore = false;
    for (const b of moreBtns) { const tx = (await b.textContent()) || ""; if (tx.includes("もっと見る")) { await b.click(); pressedMore = true; break; } }
    if (!pressedMore) issues.push("CLOSET: 'もっと見る' collapse button not found");
    await page.waitForTimeout(150); await shot("13closet-expanded"); await ovf("closet-expanded");
    await reset();

    // バトル: CaseSelect -> Topic -> Chat -> プレイ -> 結果
    await page.click("#start"); await page.waitForSelector(".caserow[data-id]");
    await shot("14caseselect"); await ovf("caseselect");
    await page.locator(".caserow[data-id]").first().click();
    await page.waitForSelector("#go", { timeout: 4000 }); await shot("15topic"); await ovf("topic");
    await page.click("#go"); await page.waitForSelector(".chip", { timeout: 4000 });
    await shot("16chat"); await ovf("chat");
    let result = null;
    for (let i = 0; i < 45; i++) {
      if (await page.$("#share")) { result = "win"; break; }
      if (await page.$("#retry")) { result = "lose"; break; }
      const chip = await page.$(".chip:not([disabled])");
      if (chip) { await chip.click(); await page.waitForTimeout(900); }
      else { await page.waitForTimeout(400); }
    }
    await shot("17battle-result-" + (result || "none"));
    if (!result) issues.push("BATTLE: no result reached after 16 turns");
    else { await ovf("result-" + result); // 結果のボタンでホームへ
      const homeBtn = await page.$("#home"); if (homeBtn) { await homeBtn.click(); await page.waitForSelector(".logo", { timeout: 4000 }).catch(()=>issues.push("RESULT: #home did not return to Home")); } else issues.push("RESULT: #home button missing"); }
    await reset();

    // 強制レンダリング（勝利/敗北/隠し演出の見た目）
    const hasFns = await page.evaluate(() => ["Win","Lose","secretCutscene"].every(f => typeof window[f] === "function"));
    if (!hasFns) issues.push("WARN: screen functions not global (Win/Lose/secretCutscene) - skipping forced renders");
    else {
      await page.evaluate(() => window.Win({score:9200,rk:{r:"SSS",sub:"rankSubSSS"},turns:5,secs:42,heart:78,maxCombo:7,titleName:"論破王",apology:"……申し訳ございませんでした。弊社の不手際でございました。",topicTitle:"解約したのに課金",myPos:1,total:42,best:9200,species:"c4",firstSSS:false}));
      await page.waitForSelector("#share", { timeout: 4000 }); await page.waitForTimeout(400); await shot("18win-forced"); await ovf("win-forced");
      await page.evaluate(() => window.Lose({turns:9,reason:"heartEmpty",species:"c2"}));
      await page.waitForSelector("#retry", { timeout: 4000 }); await shot("19lose-forced"); await ovf("lose-forced");
      await page.evaluate(() => window.secretCutscene(function(){}));
      await page.waitForTimeout(400); await shot("20secret-cutscene"); await ovf("secret-cutscene");
    }
  });

  // ---------- 2) 小型端末 (iPhone SE 相当 360x640) で横スクロール重点 ----------
  await run({ width: 360, height: 640 }, "small", async (page, shot, ovf) => {
    await page.addInitScript(() => { try { localStorage.setItem("sns_onboarded","true"); localStorage.setItem("sns_tut","true"); localStorage.setItem("sns_profile", JSON.stringify({name:"SE",char:"c0",color:"cream",hat:"none",frame:"none",badge:false})); localStorage.setItem("sns_ach", JSON.stringify({bestRankIdx:5,minWorldPos:1,totalWins:9999})); localStorage.setItem("sns_sss","true"); } catch(e){} });
    await page.goto(BASE, { waitUntil: "load" });
    await page.waitForSelector(".logo", { timeout: 6000 });
    await shot("21se-home"); await ovf("se-home");
    await page.evaluate(() => window.Closet()); await page.waitForSelector("#species"); await shot("22se-closet"); await ovf("se-closet");
    await page.evaluate(() => window.Ranking("ward")); await page.waitForSelector(".tabs"); await shot("23se-ranking"); await ovf("se-ranking");
    await page.evaluate(() => window.CaseSelect()); await page.waitForSelector(".caserow"); await shot("24se-caseselect"); await ovf("se-caseselect");
  });

  await browser.close();
  console.log("\n===== E2E RESULT =====");
  console.log("Console/page errors: " + errors.length);
  errors.forEach(e => console.log("  ✗ " + e));
  console.log("Layout/behavior issues: " + issues.length);
  issues.forEach(i => console.log("  ✗ " + i));
  console.log("Screenshots: " + shots.length + " in " + DIR + "/");
  console.log(errors.length === 0 && issues.length === 0 ? "\n✅ ALL CLEAN" : "\n⚠️ ISSUES FOUND");
  process.exitCode = (errors.length || issues.length) ? 1 : 0;
})();
