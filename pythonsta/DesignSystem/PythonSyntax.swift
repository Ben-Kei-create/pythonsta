//
//  PythonSyntax.swift
//  pythonsta
//
//  Lightweight Python tokenizer used by PythonCodeBlock.
//  Not a full parser — enough to colour keywords, strings, comments,
//  numbers, and builtins so lesson snippets stay readable.
//

import SwiftUI

enum PythonSyntax {
    private static let keywords: Set<String> = [
        "False", "None", "True", "and", "as", "assert", "async", "await",
        "break", "class", "continue", "def", "del", "elif", "else", "except",
        "finally", "for", "from", "global", "if", "import", "in", "is",
        "lambda", "nonlocal", "not", "or", "pass", "raise", "return", "try",
        "while", "with", "yield"
    ]

    private static let builtins: Set<String> = [
        "print", "len", "range", "type", "int", "str", "float", "bool",
        "list", "dict", "set", "tuple", "input", "sum", "min", "max",
        "abs", "sorted", "enumerate", "zip", "map", "filter", "open",
        "isinstance", "round"
    ]

    static func highlight(_ source: String) -> AttributedString {
        var output = AttributedString()
        let chars = Array(source)
        var i = 0

        func append(_ text: String, color: Color, weight: Font.Weight = .regular) {
            var piece = AttributedString(text)
            piece.foregroundColor = color
            piece.font = .system(.body, design: .monospaced).weight(weight)
            output.append(piece)
        }

        while i < chars.count {
            let c = chars[i]

            if c == "#" {
                var j = i
                while j < chars.count && chars[j] != "\n" { j += 1 }
                append(String(chars[i..<j]), color: .codeComment)
                i = j
                continue
            }

            if c == "\"" || c == "'" {
                let quote = c
                var j = i + 1
                var escaped = false
                while j < chars.count {
                    let ch = chars[j]
                    if escaped {
                        escaped = false
                    } else if ch == "\\" {
                        escaped = true
                    } else if ch == quote {
                        j += 1
                        break
                    } else if ch == "\n" {
                        break
                    }
                    j += 1
                }
                append(String(chars[i..<j]), color: .codeString)
                i = j
                continue
            }

            if c.isNumber || (c == "." && i + 1 < chars.count && chars[i + 1].isNumber) {
                var j = i
                while j < chars.count && (chars[j].isNumber || chars[j] == "." || chars[j] == "_") {
                    j += 1
                }
                append(String(chars[i..<j]), color: .codeNumber)
                i = j
                continue
            }

            if c.isLetter || c == "_" {
                var j = i
                while j < chars.count && (chars[j].isLetter || chars[j].isNumber || chars[j] == "_") {
                    j += 1
                }
                let word = String(chars[i..<j])
                if keywords.contains(word) {
                    append(word, color: .codeKeyword, weight: .semibold)
                } else if builtins.contains(word) {
                    append(word, color: .codeBuiltin, weight: .medium)
                } else {
                    append(word, color: .codeText)
                }
                i = j
                continue
            }

            if "()[]{}:,.=+-*/<>!%&|^~".contains(c) {
                append(String(c), color: .codePunct)
                i += 1
                continue
            }

            append(String(c), color: .codeText)
            i += 1
        }

        return output
    }
}

struct PythonCodeBlock: View {
    let code: String
    var filename: String = "example.py"

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Circle().fill(Color.errorRed).frame(width: 8, height: 8)
                Circle().fill(Color.warmYellow).frame(width: 8, height: 8)
                Circle().fill(Color.successGreen).frame(width: 8, height: 8)
                Spacer()
                Text(filename)
                    .font(.system(.caption2, design: .monospaced).weight(.medium))
                    .foregroundColor(Color.codeComment)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.codeTitleBar)

            ScrollView(.horizontal, showsIndicators: false) {
                Text(PythonSyntax.highlight(code))
                    .lineSpacing(6)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
            }
            .background(Color.codeBackground)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Pythonコード")
        .accessibilityValue(code)
    }
}
