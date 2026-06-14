import SwiftUI

/// チャットの吹き出し。AI = 白・左・細グレー枠 / ユーザー = 青・右・白文字 (画面設計 §S3)。
struct ChatBubble: View {
    let message: MessageItem

    private var isUser: Bool { message.sender == .user }
    private var isSystem: Bool { message.sender == .system }

    var body: some View {
        if isSystem {
            systemBubble
        } else {
            HStack {
                if isUser { Spacer(minLength: Theme.Spacing.xl) }
                bubble
                if !isUser { Spacer(minLength: Theme.Spacing.xl) }
            }
        }
    }

    private var bubble: some View {
        Text(message.text)
            .font(Theme.Font.chatBody)
            .foregroundStyle(isUser ? Color.white : Theme.Color.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm + 2)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.bubble, style: .continuous)
                    .fill(isUser ? Theme.Color.userBubble : Theme.Color.aiBubble)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.bubble, style: .continuous)
                    .stroke(Theme.Color.line, lineWidth: isUser ? 0 : 1)
            )
            .accessibilityElement(children: .combine)
            .accessibilityLabel((isUser ? "あなた: " : "サポート: ") + message.text)
    }

    private var systemBubble: some View {
        Text(message.text)
            .font(Theme.Font.sub(12))
            .foregroundStyle(Theme.Color.inkSub)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.xs)
    }
}
