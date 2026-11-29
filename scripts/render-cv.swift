import AppKit
import CoreText
import PDFKit

let source = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
let output = URL(fileURLWithPath: CommandLine.arguments[2])
let text = NSMutableAttributedString()
for line in source.components(separatedBy: .newlines) {
    let heading = line.hasPrefix("# ") ? 1 : line.hasPrefix("## ") ? 2 : line.hasPrefix("### ") ? 3 : 0
    let content = heading > 0 ? String(line.dropFirst(heading + 1)) : line
    let font = heading == 1 ? NSFont.boldSystemFont(ofSize: 17) : heading == 2 ? NSFont.boldSystemFont(ofSize: 11) : heading == 3 ? NSFont.boldSystemFont(ofSize: 10.5) : NSFont.systemFont(ofSize: 10)
    let paragraph = NSMutableParagraphStyle()
    paragraph.lineSpacing = 2
    paragraph.paragraphSpacing = heading == 2 ? 5 : 2
    text.append(NSAttributedString(string: content + "\n", attributes: [.font: font, .foregroundColor: NSColor.black, .paragraphStyle: paragraph]))
}
let framesetter = CTFramesetterCreateWithAttributedString(text)
var page = CGRect(x: 0, y: 0, width: 595.28, height: 841.89)
let context = CGContext(output as CFURL, mediaBox: &page, nil)!
let bounds = CGRect(x: 48, y: 48, width: page.width - 96, height: page.height - 96)
let path = CGPath(rect: bounds, transform: nil)
var position = 0
while position < text.length {
    let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: position, length: 0), path, nil)
    let count = CTFrameGetVisibleStringRange(frame).length
    precondition(count > 0, "CV text does not fit on a page")
    context.beginPDFPage(nil)
    CTFrameDraw(frame, context)
    context.endPDFPage()
    position += count
}
context.closePDF()
let pdf = PDFDocument(url: output)!
precondition(pdf.string?.contains("NGUYEN QUANG THO") == true && pdf.string?.contains("PROFESSIONAL EXPERIENCE") == true, "PDF text extraction failed")
print("Created \(output.path) (\(pdf.pageCount) pages); text extraction passed.")
