// 多言語UI文字列。ja/en は全カバー、zh/ko/es は主要文字列、fr/pt/de は en にフォールバック。
// （お題シナリオ本文の多言語化は別途のコンテンツ作業。ここはUIチャンク）
window.SNS_LANGS = [
  {code:"ja",name:"日本語",flag:"🇯🇵"},
  {code:"en",name:"English",flag:"🇺🇸"},
  {code:"zh",name:"中文",flag:"🇨🇳"},
  {code:"ko",name:"한국어",flag:"🇰🇷"},
  {code:"es",name:"Español",flag:"🇪🇸"},
  {code:"fr",name:"Français",flag:"🇫🇷"},
  {code:"pt",name:"Português",flag:"🇧🇷"},
  {code:"de",name:"Deutsch",flag:"🇩🇪"},
];
window.SNS_STR = {
  ja:{
    tagline:"謝らないAIサポートに、土下座させろ。",
    start:"▶ お問い合わせを始める", daily:"📅 デイリーお題", ranking:"🏆 ランキング", closet:"👗 着せ替え",
    collection:"🎖 コレクション", lang:"🌐 言語", region:"📍 地域設定", bestRank:"最高ランク", bestScore:"最高謝罪指数",
    opponent:"対戦相手：GENERICORP AI-7号", caseFile:"受付票 / お問い合わせ案件", subject:"件名", detail:"ご用件", evidence:"手札（証跡）",
    startBattle:"⚔ 問い合わせ開始", turn:"ターン", sorryGauge:"😾 謝罪ゲージ", heart:"❤ 心臓",
    strong:"✎ 強気カード（自由入力）", strongNote:"AI連携はフェーズ3（本プロト未実装）",
    fxWeak:"急所!! 謝罪+", fxAligned:"効いた！ 謝罪+", fxGlance:"かすった 謝罪+", fxRepeat:"同じ手は通じない…", fxDodge:"躱された… 心臓", fxBackfire:"口実を与えた！ 心臓", combo:"COMBO ×",
    winTitle:"謝罪を引き出した！", scoreLabel:"謝罪指数", titleGot:"獲得称号", turns:"ターン数", maxCombo:"最大コンボ", clearTime:"クリアタイム", yourRank:"今月の順位", newRecord:"★ NEW RECORD ★",
    share:"📋 戦績をコピーしてシェア", shared:"✓ コピーしました！", next:"▶ 次の案件へ", home:"ホーム",
    loseStamp:"査定外", loseSub:"— ご縁がありませんでした —", disconnected:"お客様との回線が切断されました",
    faqTitle:"本件はFAQにて承ります", faqDetail:"「よくあるご質問」をご確認のうえ、改めてお問い合わせください。なお該当項目は現在準備中でございます。",
    callTitle:"担当の者よりお電話いたします", callDetail:"折り返し担当の者よりお電話を差し上げます。お電話の時期は未定でございます。",
    turnsKept:"ターン粘った", aiNeverSorry:"AI-7号は最後まで謝りませんでした。", retry:"🔁 もう一度",
    rankTitle:"🏆 ランキング", monthLabel:"度ランキング", resetIn:"リセットまで", days:"日", demoNote:"※デモ集計（本番はサーバーで全世界集計）。",
    scopeWorld:"🌍 世界", scopeCountry:"🏳 国", scopePref:"🗾 都道府県", scopeCity:"🏙 市", scopeWard:"📮 区",
    rankEmpty:"記録がありません。", you:"あなた", setRegionFirst:"地域別ランキングを見るには地域設定が必要です。", goRegion:"📍 地域を設定する",
    closetTitle:"👗 着せ替え / プロフィール", avatar:"アバター", color:"カラー", hat:"ぼうし", frame:"フレーム", badgeItem:"認証バッジ",
    nameLabel:"表示名", locked:"🔒 ランカー報酬", equip:"装備", verified:"認証済み", save:"保存する", saved:"保存しました",
    regionTitle:"📍 地域設定", country:"国", pref:"都道府県 / 州", city:"市", ward:"区", useGPS:"📍 現在地から自動設定", gpsFail:"位置情報を取得できませんでした。手動で選択してください。", gpsOK:"現在地を設定しました", notSet:"未設定",
    collTitle:"🎖 コレクション", collTitles:"認定称号", collApologies:"AIの断末魔コレクション", collEmpty:"まだありません", notCertified:"未認定", unlockCond:"条件を満たすと記録されます。",
    back:"‹", close:"閉じる", rankSubSSS:"伝説のクレーマー", rankSubSS:"レジェンド対応案件", rankSubS:"本社預かり案件", rankSubA:"手強いお客様", rankSubB:"標準的なご意見", rankSubC:"なんとか謝らせた",
    phEthos:"エートス", phDefl:"要点ずらし", phBlame:"責任転嫁", phResig:"観念",
    scenarioNote:"※シナリオは日本語版。多言語シナリオは順次対応。", langTitle:"🌐 言語を選択 / Language",
  },
  en:{
    tagline:"Make the AI that never apologizes grovel.",
    start:"▶ Start an inquiry", daily:"📅 Daily case", ranking:"🏆 Ranking", closet:"👗 Dress-up",
    collection:"🎖 Collection", lang:"🌐 Language", region:"📍 Region", bestRank:"Best rank", bestScore:"Best Apology Score",
    opponent:"Opponent: GENERICORP AI-7", caseFile:"Case File", subject:"Subject", detail:"Your request", evidence:"Your evidence",
    startBattle:"⚔ Begin inquiry", turn:"Turn", sorryGauge:"😾 Apology gauge", heart:"❤ Heart",
    strong:"✎ Bold card (free input)", strongNote:"AI integration is Phase 3 (not in this prototype)",
    fxWeak:"WEAK POINT!! Apology+", fxAligned:"Effective! Apology+", fxGlance:"Grazed. Apology+", fxRepeat:"Same move won't work…", fxDodge:"Dodged… Heart", fxBackfire:"Gave it an excuse! Heart", combo:"COMBO ×",
    winTitle:"You forced an apology!", scoreLabel:"Apology Score", titleGot:"Title earned", turns:"Turns", maxCombo:"Max combo", clearTime:"Clear time", yourRank:"Your rank this month", newRecord:"★ NEW RECORD ★",
    share:"📋 Copy result to share", shared:"✓ Copied!", next:"▶ Next case", home:"Home",
    loseStamp:"UNRANKED", loseSub:"— It wasn't meant to be —", disconnected:"The line with the customer was disconnected",
    faqTitle:"Please refer to our FAQ", faqDetail:"Kindly check our FAQ and contact us again. The relevant entry is currently under preparation.",
    callTitle:"A representative will call you back", callDetail:"A representative will call you back. The timing is undetermined.",
    turnsKept:"turns endured", aiNeverSorry:"AI-7 never apologized.", retry:"🔁 Try again",
    rankTitle:"🏆 Ranking", monthLabel:" ranking", resetIn:"Resets in", days:"days", demoNote:"*Demo data (real builds aggregate worldwide on a server).",
    scopeWorld:"🌍 World", scopeCountry:"🏳 Country", scopePref:"🗾 Prefecture/State", scopeCity:"🏙 City", scopeWard:"📮 Ward",
    rankEmpty:"No records yet.", you:"YOU", setRegionFirst:"Set your region to see local rankings.", goRegion:"📍 Set region",
    closetTitle:"👗 Dress-up / Profile", avatar:"Avatar", color:"Color", hat:"Hat", frame:"Frame", badgeItem:"Verified badge",
    nameLabel:"Display name", locked:"🔒 Ranker reward", equip:"Equip", verified:"Verified", save:"Save", saved:"Saved",
    regionTitle:"📍 Region", country:"Country", pref:"Prefecture / State", city:"City", ward:"Ward", useGPS:"📍 Auto-detect by location", gpsFail:"Couldn't get location. Please select manually.", gpsOK:"Location set", notSet:"Not set",
    collTitle:"🎖 Collection", collTitles:"Titles", collApologies:"AI's last-words collection", collEmpty:"None yet", notCertified:"Not earned", unlockCond:"Unlocked when conditions are met.",
    back:"‹", close:"Close", rankSubSSS:"Legendary Complainer", rankSubSS:"Legendary case", rankSubS:"Escalated to HQ", rankSubA:"Tough customer", rankSubB:"Standard feedback", rankSubC:"Barely got a sorry",
    phEthos:"Ethos", phDefl:"Deflection", phBlame:"Blame-shift", phResig:"Resignation",
    scenarioNote:"*Scenarios are in Japanese for now; multilingual scenarios coming.", langTitle:"🌐 Select language",
  },
  zh:{
    tagline:"让永不道歉的AI客服下跪谢罪。",
    start:"▶ 开始咨询", daily:"📅 每日案件", ranking:"🏆 排行榜", closet:"👗 换装", collection:"🎖 收藏", lang:"🌐 语言", region:"📍 地区", bestRank:"最高等级", bestScore:"最高谢罪指数",
    opponent:"对手：GENERICORP AI-7号", caseFile:"受理单", subject:"主题", detail:"您的诉求", evidence:"您的证据",
    startBattle:"⚔ 开始咨询", turn:"回合", sorryGauge:"😾 谢罪槽", heart:"❤ 心脏", strong:"✎ 强气卡（自由输入）", strongNote:"AI联动为第三阶段（本原型未实装）",
    fxWeak:"命中要害!! 谢罪+", fxAligned:"有效！ 谢罪+", fxGlance:"擦到 谢罪+", fxRepeat:"同样的手段没用了…", fxDodge:"被躲开… 心脏", fxBackfire:"给了借口！ 心脏", combo:"连击 ×",
    winTitle:"成功逼出道歉！", scoreLabel:"谢罪指数", titleGot:"获得称号", turns:"回合数", maxCombo:"最大连击", clearTime:"通关时间", yourRank:"本月排名", newRecord:"★ 新纪录 ★",
    share:"📋 复制战绩分享", shared:"✓ 已复制！", next:"▶ 下一个案件", home:"主页",
    loseStamp:"未上榜", loseSub:"— 缘分未到 —", disconnected:"与客户的通话已断开",
    faqTitle:"请查阅FAQ", faqDetail:"请先查看常见问题后再次联系。相关条目正在准备中。", callTitle:"将由专人回电", callDetail:"将由专人回电，时间未定。",
    turnsKept:"回合坚持", aiNeverSorry:"AI-7号始终没有道歉。", retry:"🔁 再来一次",
    rankTitle:"🏆 排行榜", monthLabel:" 排行榜", resetIn:"重置剩余", days:"天", demoNote:"*演示数据（正式版由服务器全球汇总）。",
    scopeWorld:"🌍 世界", scopeCountry:"🏳 国家", scopePref:"🗾 省/都道府县", scopeCity:"🏙 市", scopeWard:"📮 区",
    rankEmpty:"暂无记录。", you:"你", setRegionFirst:"需要设置地区才能查看地区排名。", goRegion:"📍 设置地区",
    closetTitle:"👗 换装 / 资料", avatar:"头像", color:"颜色", hat:"帽子", frame:"边框", badgeItem:"认证徽章",
    nameLabel:"显示名", locked:"🔒 排名奖励", equip:"装备", verified:"已认证", save:"保存", saved:"已保存",
    regionTitle:"📍 地区设置", country:"国家", pref:"省/州", city:"市", ward:"区", useGPS:"📍 根据定位自动设置", gpsFail:"无法获取定位，请手动选择。", gpsOK:"已设置定位", notSet:"未设置",
    collTitle:"🎖 收藏", collTitles:"称号", collApologies:"AI的临终遗言收藏", collEmpty:"暂无", notCertified:"未获得", unlockCond:"满足条件后记录。",
    back:"‹", close:"关闭", rankSubSSS:"传说级投诉者", rankSubSS:"传说案件", rankSubS:"上报总部", rankSubA:"难缠的客户", rankSubB:"普通意见", rankSubC:"勉强逼出道歉",
    phEthos:"诚意", phDefl:"转移焦点", phBlame:"推卸责任", phResig:"认命", scenarioNote:"*剧情暂为日语版，多语言剧情陆续支持。", langTitle:"🌐 选择语言",
  },
  ko:{
    tagline:"절대 사과하지 않는 AI 고객센터를 무릎 꿇려라.",
    start:"▶ 문의 시작", daily:"📅 데일리 안건", ranking:"🏆 랭킹", closet:"👗 꾸미기", collection:"🎖 컬렉션", lang:"🌐 언어", region:"📍 지역", bestRank:"최고 등급", bestScore:"최고 사과지수",
    opponent:"상대: GENERICORP AI-7호", caseFile:"접수표", subject:"제목", detail:"용건", evidence:"증거 패",
    startBattle:"⚔ 문의 시작", turn:"턴", sorryGauge:"😾 사과 게이지", heart:"❤ 심장", strong:"✎ 강기 카드(자유 입력)", strongNote:"AI 연동은 3단계(본 프로토 미구현)",
    fxWeak:"급소!! 사과+", fxAligned:"효과적! 사과+", fxGlance:"스쳤다 사과+", fxRepeat:"같은 수는 안 통해…", fxDodge:"회피당함… 심장", fxBackfire:"빌미를 줬다! 심장", combo:"콤보 ×",
    winTitle:"사과를 받아냈다!", scoreLabel:"사과지수", titleGot:"획득 칭호", turns:"턴 수", maxCombo:"최대 콤보", clearTime:"클리어 시간", yourRank:"이번 달 순위", newRecord:"★ 신기록 ★",
    share:"📋 전적 복사해 공유", shared:"✓ 복사됨!", next:"▶ 다음 안건", home:"홈",
    loseStamp:"순위권 외", loseSub:"— 인연이 아니었습니다 —", disconnected:"고객님과의 회선이 끊겼습니다",
    faqTitle:"본 건은 FAQ에서 안내드립니다", faqDetail:"FAQ를 확인 후 다시 문의해 주세요. 해당 항목은 현재 준비 중입니다.", callTitle:"담당자가 전화드리겠습니다", callDetail:"담당자가 회신 전화를 드립니다. 시기는 미정입니다.",
    turnsKept:"턴 버팀", aiNeverSorry:"AI-7호는 끝까지 사과하지 않았습니다.", retry:"🔁 다시 하기",
    rankTitle:"🏆 랭킹", monthLabel:" 랭킹", resetIn:"리셋까지", days:"일", demoNote:"*데모 데이터(정식판은 서버에서 전 세계 집계).",
    scopeWorld:"🌍 세계", scopeCountry:"🏳 국가", scopePref:"🗾 도도부현/주", scopeCity:"🏙 시", scopeWard:"📮 구",
    rankEmpty:"기록이 없습니다.", you:"나", setRegionFirst:"지역 랭킹을 보려면 지역 설정이 필요합니다.", goRegion:"📍 지역 설정",
    closetTitle:"👗 꾸미기 / 프로필", avatar:"아바타", color:"색상", hat:"모자", frame:"프레임", badgeItem:"인증 배지",
    nameLabel:"표시명", locked:"🔒 랭커 보상", equip:"장착", verified:"인증됨", save:"저장", saved:"저장됨",
    regionTitle:"📍 지역 설정", country:"국가", pref:"도도부현/주", city:"시", ward:"구", useGPS:"📍 현재 위치로 자동 설정", gpsFail:"위치를 가져올 수 없습니다. 수동으로 선택하세요.", gpsOK:"위치 설정됨", notSet:"미설정",
    collTitle:"🎖 컬렉션", collTitles:"칭호", collApologies:"AI의 단말마 컬렉션", collEmpty:"아직 없음", notCertified:"미획득", unlockCond:"조건 달성 시 기록됩니다.",
    back:"‹", close:"닫기", rankSubSSS:"전설의 진상", rankSubSS:"전설 안건", rankSubS:"본사 이관", rankSubA:"까다로운 고객", rankSubB:"일반 의견", rankSubC:"겨우 사과 받음",
    phEthos:"에토스", phDefl:"논점 흐리기", phBlame:"책임 전가", phResig:"체념", scenarioNote:"*시나리오는 현재 일본어판. 다국어는 순차 대응.", langTitle:"🌐 언어 선택",
  },
  es:{
    tagline:"Haz que la IA que nunca se disculpa se arrodille.",
    start:"▶ Iniciar consulta", daily:"📅 Caso diario", ranking:"🏆 Ranking", closet:"👗 Vestir", collection:"🎖 Colección", lang:"🌐 Idioma", region:"📍 Región", bestRank:"Mejor rango", bestScore:"Mejor Índice de Disculpa",
    opponent:"Rival: GENERICORP AI-7", caseFile:"Ficha del caso", subject:"Asunto", detail:"Tu solicitud", evidence:"Tus pruebas",
    startBattle:"⚔ Empezar", turn:"Turno", sorryGauge:"😾 Barra de disculpa", heart:"❤ Corazón", strong:"✎ Carta audaz (texto libre)", strongNote:"La IA es la Fase 3 (no en este prototipo)",
    fxWeak:"¡PUNTO DÉBIL!! Disculpa+", fxAligned:"¡Efectivo! Disculpa+", fxGlance:"Rozó. Disculpa+", fxRepeat:"El mismo truco no funciona…", fxDodge:"Esquivado… Corazón", fxBackfire:"¡Le diste una excusa! Corazón", combo:"COMBO ×",
    winTitle:"¡Lograste una disculpa!", scoreLabel:"Índice de Disculpa", titleGot:"Título obtenido", turns:"Turnos", maxCombo:"Combo máx.", clearTime:"Tiempo", yourRank:"Tu puesto este mes", newRecord:"★ NUEVO RÉCORD ★",
    share:"📋 Copiar y compartir", shared:"✓ ¡Copiado!", next:"▶ Siguiente caso", home:"Inicio",
    loseStamp:"SIN RANGO", loseSub:"— No pudo ser —", disconnected:"Se cortó la línea con el cliente",
    faqTitle:"Consulte nuestras FAQ", faqDetail:"Revise las preguntas frecuentes y vuelva a contactarnos. La entrada está en preparación.", callTitle:"Un agente le llamará", callDetail:"Un agente le devolverá la llamada. La fecha está por determinar.",
    turnsKept:"turnos aguantados", aiNeverSorry:"AI-7 nunca se disculpó.", retry:"🔁 Reintentar",
    rankTitle:"🏆 Ranking", monthLabel:"", resetIn:"Se reinicia en", days:"días", demoNote:"*Datos de demo (la versión real agrega a nivel mundial en servidor).",
    scopeWorld:"🌍 Mundo", scopeCountry:"🏳 País", scopePref:"🗾 Provincia/Estado", scopeCity:"🏙 Ciudad", scopeWard:"📮 Distrito",
    rankEmpty:"Sin registros.", you:"TÚ", setRegionFirst:"Configura tu región para ver rankings locales.", goRegion:"📍 Configurar región",
    closetTitle:"👗 Vestir / Perfil", avatar:"Avatar", color:"Color", hat:"Sombrero", frame:"Marco", badgeItem:"Insignia verificada",
    nameLabel:"Nombre", locked:"🔒 Recompensa de ranking", equip:"Equipar", verified:"Verificado", save:"Guardar", saved:"Guardado",
    regionTitle:"📍 Región", country:"País", pref:"Provincia/Estado", city:"Ciudad", ward:"Distrito", useGPS:"📍 Detectar por ubicación", gpsFail:"No se pudo obtener la ubicación. Selecciona manualmente.", gpsOK:"Ubicación establecida", notSet:"Sin definir",
    collTitle:"🎖 Colección", collTitles:"Títulos", collApologies:"Últimas palabras de la IA", collEmpty:"Nada aún", notCertified:"No obtenido", unlockCond:"Se desbloquea al cumplir las condiciones.",
    back:"‹", close:"Cerrar", rankSubSSS:"Quejica Legendario", rankSubSS:"Caso legendario", rankSubS:"Escalado a central", rankSubA:"Cliente difícil", rankSubB:"Opinión estándar", rankSubC:"Apenas una disculpa",
    phEthos:"Ethos", phDefl:"Desvío", phBlame:"Culpa a otros", phResig:"Resignación", scenarioNote:"*Los escenarios están en japonés por ahora.", langTitle:"🌐 Elegir idioma",
  },
};
// 追加: プレイヤー名オンボーディング
Object.assign(window.SNS_STR.ja,{onboardTitle:"プレイヤー名を決めよう",onboardSub:"ランキングや戦績に表示される名前です。あとで「着せ替え」からも変更できます。",namePlaceholder:"ニックネーム（16文字まで）",decide:"▶ この名前で始める",editName:"名前を変更",nameSaved:"名前を保存しました"});
Object.assign(window.SNS_STR.en,{onboardTitle:"Choose your name",onboardSub:"Shown on rankings and results. You can change it later in Dress-up.",namePlaceholder:"Nickname (up to 16)",decide:"▶ Start with this name",editName:"Edit name",nameSaved:"Name saved"});
Object.assign(window.SNS_STR.zh,{onboardTitle:"设置玩家名",onboardSub:"将显示在排行榜和战绩中，之后可在换装中修改。",namePlaceholder:"昵称（最多16字）",decide:"▶ 用这个名字开始",editName:"修改名字",nameSaved:"已保存名字"});
Object.assign(window.SNS_STR.ko,{onboardTitle:"플레이어 이름 정하기",onboardSub:"랭킹과 전적에 표시됩니다. 나중에 꾸미기에서 변경할 수 있어요.",namePlaceholder:"닉네임(16자까지)",decide:"▶ 이 이름으로 시작",editName:"이름 변경",nameSaved:"이름을 저장했어요"});
Object.assign(window.SNS_STR.es,{onboardTitle:"Elige tu nombre",onboardSub:"Se muestra en rankings y resultados. Puedes cambiarlo luego en Vestir.",namePlaceholder:"Apodo (hasta 16)",decide:"▶ Empezar con este nombre",editName:"Cambiar nombre",nameSaved:"Nombre guardado"});
// 追加: 広告
Object.assign(window.SNS_STR.ja,{adLabel:"広告",adNote:"※AdMob統合時に実際の広告が表示されます（本番はSDK・アカウント要）",adReward:"🎬 動画広告を見てコンティニュー",adWatching:"広告を再生中…",adClose:"閉じて続ける"});
Object.assign(window.SNS_STR.en,{adLabel:"AD",adNote:"*Real ads appear once AdMob is integrated (needs SDK/account).",adReward:"🎬 Watch ad to continue",adWatching:"Playing ad…",adClose:"Close & continue"});
Object.assign(window.SNS_STR.zh,{adLabel:"广告",adNote:"*接入AdMob后显示真实广告（需SDK/账号）。",adReward:"🎬 看视频广告继续",adWatching:"广告播放中…",adClose:"关闭并继续"});
Object.assign(window.SNS_STR.ko,{adLabel:"광고",adNote:"*AdMob 연동 시 실제 광고 표시(SDK/계정 필요).",adReward:"🎬 동영상 광고 보고 계속",adWatching:"광고 재생 중…",adClose:"닫고 계속"});
Object.assign(window.SNS_STR.es,{adLabel:"ANUNCIO",adNote:"*Los anuncios reales aparecen al integrar AdMob (requiere SDK/cuenta).",adReward:"🎬 Ver anuncio para continuar",adWatching:"Reproduciendo anuncio…",adClose:"Cerrar y continuar"});
// 追加: 案件選択 / 難易度 / 隠しエリア / 動物
Object.assign(window.SNS_STR.ja,{chooseCase:"案件を選ぶ",randomCase:"おまかせ（ランダム）",difficulty:"難易度",species:"動物",enter:"この案件に挑む",secretArea:"🔥 隠しエリア",secretLocked:"??? （SSSランク到達で解放）",secretUnlock:"隠しエリア 解放",secretSub:"クリア率 0.01%。生還者はほぼいない。",secretEnter:"⚠ 魔界へ挑む",blocked:"完全防御！",diff1:"入門",diff2:"初級",diff3:"中級",diff4:"上級",diff5:"鬼級",diff6:"魔界"});
Object.assign(window.SNS_STR.en,{chooseCase:"Choose a case",randomCase:"Random",difficulty:"Difficulty",species:"Animal",enter:"Take this case",secretArea:"🔥 Secret Area",secretLocked:"??? (Unlock at rank SSS)",secretUnlock:"SECRET AREA UNLOCKED",secretSub:"Clear rate 0.01%. Almost no survivors.",secretEnter:"⚠ Enter the abyss",blocked:"BLOCKED!",diff1:"Intro",diff2:"Easy",diff3:"Normal",diff4:"Hard",diff5:"Brutal",diff6:"Abyss"});
Object.assign(window.SNS_STR.zh,{chooseCase:"选择案件",randomCase:"随机",difficulty:"难度",species:"动物",enter:"接受此案件",secretArea:"🔥 隐藏区域",secretLocked:"??? （达到SSS级解锁）",secretUnlock:"隐藏区域 解锁",secretSub:"通关率 0.01%。几乎无人生还。",secretEnter:"⚠ 挑战魔界",blocked:"完全防御！",diff1:"入门",diff2:"初级",diff3:"中级",diff4:"高级",diff5:"鬼级",diff6:"魔界"});
Object.assign(window.SNS_STR.ko,{chooseCase:"안건 선택",randomCase:"랜덤",difficulty:"난이도",species:"동물",enter:"이 안건에 도전",secretArea:"🔥 히든 에리어",secretLocked:"??? (SSS 등급 달성 시 해금)",secretUnlock:"히든 에리어 해금",secretSub:"클리어율 0.01%. 생환자는 거의 없다.",secretEnter:"⚠ 마계에 도전",blocked:"완전 방어！",diff1:"입문",diff2:"초급",diff3:"중급",diff4:"상급",diff5:"귀급",diff6:"마계"});
Object.assign(window.SNS_STR.es,{chooseCase:"Elegir caso",randomCase:"Aleatorio",difficulty:"Dificultad",species:"Animal",enter:"Tomar este caso",secretArea:"🔥 Zona secreta",secretLocked:"??? (Se desbloquea en rango SSS)",secretUnlock:"ZONA SECRETA DESBLOQUEADA",secretSub:"Tasa de éxito 0,01%. Casi sin supervivientes.",secretEnter:"⚠ Entrar al abismo",blocked:"¡BLOQUEADO!",diff1:"Intro",diff2:"Fácil",diff3:"Normal",diff4:"Difícil",diff5:"Brutal",diff6:"Abismo"});
// 追加: キャラ / 得意技
Object.assign(window.SNS_STR.ja,{character:"キャラクター",skill:"得意技",costume:"着せ替え",equipped:"装備中"});
Object.assign(window.SNS_STR.en,{character:"Character",skill:"Skill",costume:"Costume",equipped:"Equipped"});
Object.assign(window.SNS_STR.zh,{character:"角色",skill:"特长",costume:"装扮",equipped:"装备中"});
Object.assign(window.SNS_STR.ko,{character:"캐릭터",skill:"특기",costume:"꾸미기",equipped:"장착 중"});
Object.assign(window.SNS_STR.es,{character:"Personaje",skill:"Habilidad",costume:"Disfraz",equipped:"Equipado"});
// 追加: 遊び方チュートリアル
Object.assign(window.SNS_STR.ja,{
 ht1t:"🎯 目的",ht1b:"謝らないAIサポート「AI-7号」を問い詰めて、謝罪ゲージ😾を満タンにすれば勝ち！「申し訳ございませんでした」を引き出そう。",
 ht2t:"🗣️ 返答を選ぶ",ht2b:"返答には 🔎証拠 ⚖正論 ⏱時系列 🔥詰め 💢情 の種類が。いまの論点に“噛み合う”手を選ぶと謝罪ゲージが伸びる。",
 ht3t:"⚠️ 躱されると不利",ht3b:"ズレた手や同じ手の連投は躱され、心臓❤が減る。心臓ゼロかターン切れで敗北。AIは論点をずらす→正しい手を見抜こう。急所は大ダメージ＆コンボ！",
 ht4t:"🏆 育てて競う",ht4b:"勝つとキャラ（得意技）や着せ替えが解放。ランキングで競い、SSSなら隠しエリアも…。さあ始めよう！",
 htNext:"次へ",htStart:"▶ はじめる",htSkip:"スキップ",help:"遊び方"});
Object.assign(window.SNS_STR.ja,{showMore:"もっと見る",showLess:"閉じる",otherInput:"その他（直接入力）",selectPlaceholder:"選択してください"});
Object.assign(window.SNS_STR.en,{showMore:"Show all",showLess:"Collapse",otherInput:"Other (type it in)",selectPlaceholder:"Select…"});
Object.assign(window.SNS_STR.zh,{showMore:"查看全部",showLess:"收起",otherInput:"其他（手动输入）",selectPlaceholder:"请选择"});
Object.assign(window.SNS_STR.ko,{showMore:"더 보기",showLess:"접기",otherInput:"기타(직접 입력)",selectPlaceholder:"선택하세요"});
Object.assign(window.SNS_STR.es,{showMore:"Ver todo",showLess:"Contraer",otherInput:"Otro (escríbelo)",selectPlaceholder:"Selecciona…"});
Object.assign(window.SNS_STR.en,{
 ht1t:"🎯 Goal",ht1b:"Corner AI-7, the support bot that never apologizes, and fill the Apology gauge 😾 to win — force out a real \"We are terribly sorry.\"",
 ht2t:"🗣️ Pick a reply",ht2b:"Replies have types: 🔎Evidence ⚖Logic ⏱Timeline 🔥Pressure 💢Emotion. Pick the one that fits the current point to raise the Apology gauge.",
 ht3t:"⚠️ Don't get dodged",ht3b:"Off-point or repeated moves get dodged and drain your Heart ❤. Heart 0 or out of turns = lose. The AI shifts the topic — find the right move. Weak points hit big & combo!",
 ht4t:"🏆 Grow & compete",ht4b:"Wins unlock characters (skills) and outfits. Climb the rankings — and rank SSS opens a secret area… Let's go!",
 htNext:"Next",htStart:"▶ Start",htSkip:"Skip",help:"How to play"});
Object.assign(window.SNS_STR.zh,{
 ht1t:"🎯 目标",ht1b:"逼问绝不道歉的AI客服「AI-7号」，把谢罪槽😾填满即获胜！逼出一句“非常抱歉”。",
 ht2t:"🗣️ 选择回复",ht2b:"回复分为 🔎证据 ⚖正论 ⏱时间线 🔥逼问 💢情感。选中与当前争点“契合”的手，谢罪槽就会上升。",
 ht3t:"⚠️ 被躲开就吃亏",ht3b:"跑题或重复同一手会被躲开，心脏❤减少。心脏归零或回合用尽即失败。AI会转移争点→看穿正确的手。命中要害大伤害＋连击！",
 ht4t:"🏆 养成与竞争",ht4b:"获胜可解锁角色（特长）与装扮。在排行榜竞争，达到SSS还能开启隐藏区域…出发吧！",
 htNext:"下一步",htStart:"▶ 开始",htSkip:"跳过",help:"玩法"});
Object.assign(window.SNS_STR.ko,{
 ht1t:"🎯 목표",ht1b:"절대 사과하지 않는 AI 상담원 「AI-7호」를 몰아붙여 사과 게이지😾를 가득 채우면 승리! ‘대단히 죄송합니다’를 받아내자.",
 ht2t:"🗣️ 답변 선택",ht2b:"답변에는 🔎증거 ⚖정론 ⏱타임라인 🔥압박 💢감정 종류가. 지금 논점에 ‘맞는’ 수를 고르면 사과 게이지가 오른다.",
 ht3t:"⚠️ 흘려지면 불리",ht3b:"빗나간 수·같은 수 반복은 흘려져 심장❤이 줄어든다. 심장 0 또는 턴 종료 시 패배. AI는 논점을 바꾼다→올바른 수를 간파! 급소는 큰 피해＆콤보!",
 ht4t:"🏆 키우고 경쟁",ht4b:"승리하면 캐릭터(특기)와 꾸미기가 해금. 랭킹에서 경쟁하고 SSS면 히든 에리어도…자, 시작!",
 htNext:"다음",htStart:"▶ 시작",htSkip:"건너뛰기",help:"플레이 방법"});
Object.assign(window.SNS_STR.es,{
 ht1t:"🎯 Objetivo",ht1b:"Acorrala a AI-7, el bot que nunca se disculpa, y llena la barra de Disculpa 😾 para ganar: arráncale un \"¡Lo sentimos mucho!\".",
 ht2t:"🗣️ Elige respuesta",ht2b:"Las respuestas tienen tipos: 🔎Pruebas ⚖Lógica ⏱Cronología 🔥Presión 💢Emoción. Elige la que encaje con el punto actual.",
 ht3t:"⚠️ Que no te esquiven",ht3b:"Lo fuera de tema o repetir movimiento se esquiva y baja tu Corazón ❤. Corazón 0 o sin turnos = pierdes. La IA cambia de tema: halla el movimiento correcto. ¡Los puntos débiles hacen combo!",
 ht4t:"🏆 Mejora y compite",ht4b:"Ganar desbloquea personajes (habilidades) y atuendos. Sube en el ranking; el rango SSS abre una zona secreta… ¡Vamos!",
 htNext:"Siguiente",htStart:"▶ Empezar",htSkip:"Saltar",help:"Cómo jugar"});
