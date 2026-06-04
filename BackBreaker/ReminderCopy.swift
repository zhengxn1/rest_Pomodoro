import Foundation

enum ReminderCopy {
    static let titles = [
        "🚨 你已经坐了太久了！",
        "🦴 颈椎正在抗议，请立即起身！",
        "⏰ 起来！你答应过自己要休息的",
        "🪑 屁股离开椅子！现在！",
        "🧘 你的身体比代码更重要",
        "🏃 站起来，走两步，就两步！",
        "💆 给颈椎放个假，它撑了很久了",
        "🔴 久坐警报！请离开屏幕至少 1 分钟"
    ]

    static let subtitles = [
        "低头，缓慢向左、向右转头各 5 次",
        "站起来，踮脚 10 次，感受小腿的拉伸",
        "双手十指交叉，向上伸展，保持 10 秒",
        "走到窗边，看 20 秒远处，让眼睛放松",
        "肩膀向后旋转 10 圈，打开胸腔",
        "喝一杯水，补充水分",
        "原地踏步 20 步，活动一下腿部",
        "做 3 次深呼吸，吸气 4 秒，呼气 6 秒"
    ]

    static let tickerCaptions = [
        "公主请起立",
        "放松一下",
        "快乐休息中",
        "身体要宠爱",
        "离开屏幕啦",
        "站起来",
        "活动肩颈",
        "喝一杯水",
        "看向远处",
        "深呼吸",
        "走两步",
        "休息一下"
    ]

    static let playfulBubbleCaptions = [
        "公主请起立",
        "公主辛苦了",
        "休息也很重要",
        "伸个懒腰吧",
        "喝口水水",
        "肩颈放假啦",
        "眼睛看看远方",
        "今天也很棒"
    ]

    static func randomTitle() -> String {
        titles.randomElement() ?? titles[0]
    }

    static func randomSubtitle() -> String {
        subtitles.randomElement() ?? subtitles[0]
    }
}
