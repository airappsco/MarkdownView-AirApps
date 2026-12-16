//
//  SwiftMathEquation.swift
//  MarkdownView
//

#if ENABLE_MATH_RENDERING

import Foundation
import SwiftMath

/// A formula found in markdown, as SwiftMath receives it.
struct SwiftMathEquation: Sendable, Hashable {
    /// The formula as written in the markdown source, with its delimiters.
    var source: String

    /// The LaTeX that SwiftMath is asked to draw.
    ///
    /// The delimiters are removed, except for an environment that SwiftMath parses directly, such as `aligned`.
    var latex: String

    init(source: String) {
        self.source = source
        self.latex = Self.latex(from: source)
    }

    /// A Boolean value that indicates whether SwiftMath can draw the formula.
    ///
    /// `MTMathUILabel` has no content, and so no size, for a formula its parser rejects and for a formula
    /// without content. A view checks this value first and shows ``source`` as text when it is `false`.
    var isRenderable: Bool {
        var error: NSError?
        guard let mathList = MTMathListBuilder.build(fromString: latex, error: &error),
              error == nil else {
            return false
        }

        return !mathList.atoms.isEmpty
    }

    private static func latex(from source: String) -> String {
        guard let mathRepresentation = MathParser(text: source).mathRepresentations.first,
              mathRepresentation.range == source.startIndex..<source.endIndex,
              !mathRepresentation.kind.preservesTerminatorsWhenRendering else {
            return source
        }

        let contentStartIndex = source.index(
            mathRepresentation.range.lowerBound,
            offsetBy: mathRepresentation.kind.leftTerminator.count
        )
        let contentEndIndex = source.index(
            mathRepresentation.range.upperBound,
            offsetBy: -mathRepresentation.kind.rightTerminator.count
        )
        return String(source[contentStartIndex..<contentEndIndex])
    }
}

#endif
