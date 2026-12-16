//
//  SwiftMathEquationTests.swift
//  MarkdownView
//

#if ENABLE_MATH_RENDERING

import Testing
@testable import MarkdownView

@Suite("SwiftMath Equation")
struct SwiftMathEquationTests {
    @Test(
        "A readable formula is drawn",
        .tags(.math, .rendering),
        arguments: [
            #"$E = mc^2$"#,
            #"\(\bar{x} = \frac{1}{n}\sum_{i=1}^{n}x_i\)"#,
            #"$$\int_{0}^{1} x^2\,dx = \frac{1}{3}$$"#,
            "\\[\n\\sqrt{a^2 + b^2}\n\\]",
            "\\begin{equation}\nE = mc^2\n\\end{equation}",
            #"\begin{aligned} a &= b \\ c &= d \end{aligned}"#,
            #"x^2"#,
        ]
    )
    func readableFormulaIsRenderable(source: String) {
        #expect(SwiftMathEquation(source: source).isRenderable)
    }

    @Test(
        "A formula SwiftMath cannot read falls back to its raw text",
        .tags(.math, .rendering),
        arguments: [
            #"$\notacommand{x}$"#,
            #"\(\notacommand{x}\)"#,
            #"$$\notacommand{x}$$"#,
            "\\[\n\\notacommand{x}\n\\]",
            #"$\frac{a}{b$"#,
            #"\begin{aligned} a &= \notacommand{x} \end{aligned}"#,
            #"\notacommand{x}"#,
        ]
    )
    func unreadableFormulaIsNotRenderable(source: String) {
        let equation = SwiftMathEquation(source: source)

        #expect(!equation.isRenderable)
        #expect(equation.source == source)
    }

    @Test(
        "An empty formula falls back to its raw text",
        .tags(.math, .rendering),
        arguments: [
            #"$$$$"#,
            #"\(\)"#,
            #"\( \)"#,
            "\\[\n\\]",
            "\\begin{equation}\n\\end{equation}",
            #"${}$"#,
            "",
        ]
    )
    func emptyFormulaIsNotRenderable(source: String) {
        let equation = SwiftMathEquation(source: source)

        #expect(!equation.isRenderable)
        #expect(equation.source == source)
    }

    @Test(
        "Removes the delimiters before SwiftMath reads the formula",
        .tags(.math, .rendering),
        arguments: [
            (#"$E = mc^2$"#, #"E = mc^2"#),
            (#"\(E = mc^2\)"#, #"E = mc^2"#),
            (#"$$E = mc^2$$"#, #"E = mc^2"#),
            (#"\[E = mc^2\]"#, #"E = mc^2"#),
            (#"\begin{equation}E = mc^2\end{equation}"#, #"E = mc^2"#),
            (#"\begin{equation*}E = mc^2\end{equation*}"#, #"E = mc^2"#),
            (#"$$$$"#, ""),
            (#"E = mc^2"#, #"E = mc^2"#),
        ]
    )
    func removesDelimiters(source: String, latex: String) {
        #expect(SwiftMathEquation(source: source).latex == latex)
    }

    @Test(
        "Keeps an environment that SwiftMath parses directly",
        .tags(.math, .rendering)
    )
    func keepsStandaloneEnvironment() {
        let source = #"\begin{cases} x & y \\ z & w \end{cases}"#

        #expect(SwiftMathEquation(source: source).latex == source)
    }
}

#endif
