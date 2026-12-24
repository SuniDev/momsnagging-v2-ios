import Testing
@testable import Domain

@Suite("일기 쓰기")
struct DiaryFormTests {
    private let empty = DiaryForm(day: thisWeek.monday, editing: nil)

    private func form(title: String, content: String) -> DiaryForm {
        var form = empty
        form.title.input = title
        form.content.input = content
        return form
    }

    @Test("제목 1~30자, 내용 1~1,000자를 모두 써야 저장할 수 있다", arguments: [
        (1, 1, true), (30, 1_000, true), (31, 1, false), (1, 1_001, false), (0, 1, false), (1, 0, false)
    ])
    func lengths(title: Int, content: Int, canSave: Bool) {
        let form = form(title: String(repeating: "가", count: title), content: String(repeating: "나", count: content))
        #expect((form.diary(replacing: empty) != nil) == canSave)
    }

    @Test("앞뒤 공백은 빼고 저장하고, 줄바꿈은 그대로 둔다")
    func trims() {
        let form = form(title: " 월요일 ", content: "\n첫 줄\n둘째 줄 \n")
        #expect(form.diary(replacing: empty) == Diary(day: thisWeek.monday, title: "월요일", content: "첫 줄\n둘째 줄"))
        #expect(self.form(title: "  ", content: "내용").diary(replacing: empty) == nil)
    }

    @Test("이미 쓴 일기는 하나라도 바뀌어야 저장할 수 있다")
    func editing() {
        let diary = Diary(day: thisWeek.monday, title: "제목", content: "내용")
        let initial = DiaryForm(day: diary.day, editing: diary)
        #expect(initial.title.input == "제목")
        #expect(initial.content.input == "내용")
        #expect(!initial.hasChanges(from: initial))
        #expect(initial.diary(replacing: initial) == nil)

        var spaced = initial
        spaced.title.input += " "
        spaced.content.input += "\n"
        #expect(!spaced.hasChanges(from: initial))

        var changed = initial
        changed.content.input = "바꾼 내용"
        #expect(changed.hasChanges(from: initial))
        #expect(changed.diary(replacing: initial) == Diary(day: diary.day, title: "제목", content: "바꾼 내용"))
    }
}
