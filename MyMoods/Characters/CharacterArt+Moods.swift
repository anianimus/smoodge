import SwiftUI

// The eleven characters, drawn on a 100 x 100 canvas.
extension CharacterArt {
    // 0: shattered burst
    static let mood0 = CharacterArt(
        body: [
            Layer(fill: .body, stroke: .body, width: 5) { p in
                p.move(51, 8)
                p.line(59, 25)
                p.line(76, 11)
                p.line(77, 31)
                p.line(95, 33)
                p.line(84, 48)
                p.line(96, 63)
                p.line(80, 67)
                p.line(84, 87)
                p.line(66, 79)
                p.line(55, 93)
                p.line(45, 80)
                p.line(25, 90)
                p.line(25, 72)
                p.line(5, 70)
                p.line(17, 55)
                p.line(4, 38)
                p.line(22, 35)
                p.line(19, 14)
                p.line(39, 25)
                p.closeSubpath()
            },
        ],
        face: [
            Layer(stroke: .black, width: 4.6) { p in
                p.move(30, 39)
                p.line(41, 46)
                p.line(30, 53)
                p.move(70, 39)
                p.line(59, 46)
                p.line(70, 53)
                p.move(33, 68)
                p.quad(37.25, 60, 41.5, 68)
                p.quad(45.75, 76, 50, 68)
                p.quad(54.25, 60, 58.5, 68)
                p.quad(62.75, 76, 67, 68)
            },
        ]
    )

    // 1: cracked, tipping square
    static let mood1 = CharacterArt(
        body: [
            Layer(fill: .body, stroke: .body, width: 2, turned: -13) { p in
                p.move(29, 15)
                p.line(55, 15)
                p.line(51, 25)
                p.line(59, 29)
                p.line(57, 40)
                p.line(68, 27)
                p.line(61, 23)
                p.line(66, 15)
                p.line(71, 15)
                p.curve(78.732, 15, 85, 21.268, 85, 29)
                p.line(85, 71)
                p.curve(85, 78.732, 78.732, 85, 71, 85)
                p.line(29, 85)
                p.curve(21.268, 85, 15, 78.732, 15, 71)
                p.line(15, 29)
                p.curve(15, 21.268, 21.268, 15, 29, 15)
                p.closeSubpath()
            },
        ],
        face: [
            Layer(fill: .black, turned: -13) { p in
                p.move(28.5, 53.5)
                p.line(42, 49.5)
                p.curve(43.105, 53.228, 40.978, 57.145, 37.25, 58.25)
                p.curve(33.522, 59.355, 29.605, 57.228, 28.5, 53.5)
                p.closeSubpath()
                p.move(71.5, 53.5)
                p.line(58, 49.5)
                p.curve(56.895, 53.228, 59.022, 57.145, 62.75, 58.25)
                p.curve(66.478, 59.355, 70.395, 57.228, 71.5, 53.5)
                p.closeSubpath()
            },
            Layer(stroke: .black, width: 4.4, turned: -13) { p in
                p.move(26, 54.2)
                p.line(43.5, 49)
                p.move(74, 54.2)
                p.line(56.5, 49)
                p.move(37, 74)
                p.quad(50, 61, 63, 74)
            },
        ]
    )

    // 2: melting arch
    static let mood2 = CharacterArt(
        body: [
            Layer(fill: .body) { p in
                p.move(13, 51)
                p.curve(13, 31, 29, 15, 50, 15)
                p.curve(71, 15, 87, 31, 87, 51)
                p.line(87, 81.5)
                p.curve(87, 85.642, 83.642, 89, 79.5, 89)
                p.curve(75.358, 89, 72, 85.642, 72, 81.5)
                p.line(72, 79.5)
                p.curve(72, 77.015, 69.985, 75, 67.5, 75)
                p.curve(65.015, 75, 63, 77.015, 63, 79.5)
                p.line(63, 85)
                p.curve(63, 89.418, 59.418, 93, 55, 93)
                p.curve(50.582, 93, 47, 89.418, 47, 85)
                p.line(47, 78.5)
                p.curve(47, 76.015, 44.985, 74, 42.5, 74)
                p.curve(40.015, 74, 38, 76.015, 38, 78.5)
                p.curve(38, 85.404, 32.404, 91, 25.5, 91)
                p.curve(18.596, 91, 13, 85.404, 13, 78.5)
                p.closeSubpath()
            },
        ],
        face: [
            Layer(stroke: .black, width: 4.6) { p in
                p.move(29, 48)
                p.line(41, 43)
                p.move(68, 48)
                p.line(56, 43)
                p.move(38, 64)
                p.quad(43.5, 57, 48.5, 61)
                p.quad(53.5, 65, 59, 63)
            },
        ]
    )

    // 3: heavy lump
    static let mood3 = CharacterArt(
        body: [
            Layer(fill: .body) { p in
                p.move(5, 74)
                p.curve(5, 50, 20, 39, 45, 38)
                p.curve(58, 37.5, 66, 41, 75, 44)
                p.curve(89, 49, 95, 59, 95, 74)
                p.curve(95, 85, 88, 89, 78, 89)
                p.line(22, 89)
                p.curve(12, 89, 5, 85, 5, 74)
                p.closeSubpath()
            },
        ],
        face: [
            Layer(fill: .black) { p in
                p.move(28, 60)
                p.line(42, 60)
                p.curve(42, 63.866, 38.866, 67, 35, 67)
                p.curve(31.134, 67, 28, 63.866, 28, 60)
                p.closeSubpath()
                p.move(58, 60)
                p.line(72, 60)
                p.curve(72, 63.866, 68.866, 67, 65, 67)
                p.curve(61.134, 67, 58, 63.866, 58, 60)
                p.closeSubpath()
            },
            Layer(stroke: .black, width: 4.4) { p in
                p.move(26, 60)
                p.line(44, 60)
                p.move(56, 60)
                p.line(74, 60)
                p.move(42, 77)
                p.quad(50, 73, 58, 77)
            },
        ]
    )

    // 4: thought cloud
    static let mood4 = CharacterArt(
        body: [
            Layer(fill: .body) { p in
                p.circle(28, 45, 18)
                p.circle(47, 32, 22)
                p.circle(72, 41, 19.5)
                p.pill(9, 40, 83, 36)
                p.circle(27, 86, 6.5)
                p.circle(13, 95, 4)
            },
        ],
        face: [
            Layer(fill: .black) { p in
                p.circle(37.5, 46, 7)
                p.circle(62.5, 46, 7)
            },
            Layer(fill: .white) { p in
                p.circle(40.1, 43.2, 2.7)
                p.circle(65.1, 43.2, 2.7)
            },
            Layer(stroke: .black, width: 4.4) { p in
                p.move(47, 66)
                p.line(57, 66)
            },
        ]
    )

    // 5: soft pebble
    static let mood5 = CharacterArt(
        body: [
            Layer(fill: .body) { p in
                p.move(8, 57)
                p.curve(8, 31, 26, 17, 50, 17)
                p.curve(74, 17, 92, 31, 92, 57)
                p.curve(92, 78, 78, 86, 50, 86)
                p.curve(22, 86, 8, 78, 8, 57)
                p.closeSubpath()
            },
        ],
        face: [
            Layer(fill: .black) { p in
                p.circle(37, 51, 6.2)
                p.circle(63, 51, 6.2)
            },
            Layer(fill: .white) { p in
                p.circle(39.2, 48.6, 2.3)
                p.circle(65.2, 48.6, 2.3)
            },
            Layer(stroke: .black, width: 4.4) { p in
                p.move(43, 62.5)
                p.quad(50, 69.5, 57, 62.5)
            },
        ]
    )

    // 6: soft hill
    static let mood6 = CharacterArt(
        body: [
            Layer(fill: .body) { p in
                p.move(8, 42)
                p.curve(8, 28, 21, 21, 35, 27)
                p.curve(48, 33, 54, 42, 66, 39)
                p.curve(78, 36, 92, 36, 92, 52)
                p.line(92, 72)
                p.curve(92, 84, 85, 90, 74, 90)
                p.line(26, 90)
                p.curve(15, 90, 8, 84, 8, 72)
                p.closeSubpath()
            },
        ],
        face: [
            Layer(stroke: .black, width: 4.4) { p in
                p.move(41, 54)
                p.quad(33, 62.5, 27, 56.4)
                p.move(57, 54)
                p.quad(65, 62.5, 71, 56.4)
                p.move(39, 71)
                p.quad(49, 77.5, 59, 71)
            },
        ]
    )

    // 7: puffy star
    static let mood7 = CharacterArt(
        body: [
            Layer(fill: .body, stroke: .body, width: 17) { p in
                p.move(50, 16)
                p.line(63.23, 35.8)
                p.line(86.14, 42.26)
                p.line(71.4, 60.95)
                p.line(72.34, 84.74)
                p.line(50, 76.5)
                p.line(27.66, 84.74)
                p.line(28.6, 60.95)
                p.line(13.86, 42.26)
                p.line(36.77, 35.8)
                p.closeSubpath()
            },
        ],
        face: [
            Layer(fill: .black) { p in
                p.pill(32, 42, 9.4, 13)
                p.pill(58.6, 42, 9.4, 13)
            },
            Layer(stroke: .black, width: 4.2) { p in
                p.move(38, 65)
                p.quad(51, 74, 62, 63)
            },
        ]
    )

    // 8: laughing heart
    static let mood8 = CharacterArt(
        body: [
            Layer(fill: .body, stroke: .body, width: 8) { p in
                p.move(50, 86)
                p.curve(30, 72, 12, 56, 12, 37)
                p.curve(12, 24, 21, 16, 32, 16)
                p.curve(41, 16, 47, 21, 50, 28)
                p.curve(53, 21, 59, 16, 68, 16)
                p.curve(79, 16, 88, 24, 88, 37)
                p.curve(88, 56, 70, 72, 50, 86)
                p.closeSubpath()
            },
        ],
        face: [
            Layer(fill: .black) { p in
                p.circle(34, 38, 6.6)
                p.circle(66, 38, 6.6)
            },
            Layer(fill: .white) { p in
                p.circle(36.4, 35.5, 2.4)
                p.circle(68.4, 35.5, 2.4)
            },
            Layer(fill: .black, stroke: .black, width: 4.4) { p in
                p.move(34, 50)
                p.line(66, 50)
                p.curve(66, 63.86, 58.96, 71, 50, 71)
                p.curve(41.04, 71, 34, 63.86, 34, 50)
                p.closeSubpath()
            },
            // The tongue
            Layer(fill: .body) { p in
                p.move(41.36, 66.8)
                p.curve(43.6, 60.08, 56.4, 60.08, 58.64, 66.8)
                p.curve(54.8, 70.58, 45.2, 70.58, 41.36, 66.8)
                p.closeSubpath()
            },
        ]
    )

    // 9: scalloped flower
    static let mood9 = CharacterArt(
        body: [
            Layer(fill: .body) { p in
                p.circle(50, 50, 33)
                p.circle(50, 20, 14.5)
                p.circle(71.2, 28.8, 14.5)
                p.circle(80, 50, 14.5)
                p.circle(71.2, 71.2, 14.5)
                p.circle(50, 80, 14.5)
                p.circle(28.8, 71.2, 14.5)
                p.circle(20, 50, 14.5)
                p.circle(28.8, 28.8, 14.5)
            },
        ],
        face: [
            Layer(stroke: .black, width: 4.8) { p in
                p.move(28, 43)
                p.quad(35, 33, 42, 43)
                p.move(58, 43)
                p.quad(65, 33, 72, 43)
            },
            Layer(fill: .black, stroke: .black, width: 4) { p in
                p.move(34, 54)
                p.line(66, 54)
                p.curve(66, 66, 60, 73, 50, 73)
                p.curve(40, 73, 34, 66, 34, 54)
                p.closeSubpath()
            },
            Layer(fill: .white) { p in
                p.move(41, 68.5)
                p.curve(43, 63, 57, 63, 59, 68.5)
                p.curve(56.5, 71.5, 53.5, 72.5, 50, 72.5)
                p.curve(46.5, 72.5, 43.5, 71.5, 41, 68.5)
                p.closeSubpath()
            },
        ]
    )

    // 10: wavy sun
    static let mood10 = CharacterArt(
        body: [
            Layer(fill: .body) { p in
                p.wave(50, 50, 41, depth: 4.6, count: 10)
            },
        ],
        face: [
            Layer(stroke: .black, width: 5) { p in
                p.move(27, 42)
                p.quad(35, 29, 43, 42)
                p.move(57, 42)
                p.quad(65, 29, 73, 42)
            },
            Layer(fill: .black, stroke: .black, width: 5) { p in
                p.move(28, 51)
                p.line(72, 51)
                p.curve(72, 69, 63, 78, 50, 78)
                p.curve(37, 78, 28, 69, 28, 51)
                p.closeSubpath()
            },
            Layer(fill: .white) { p in
                p.move(30.5, 52.5)
                p.line(69.5, 52.5)
                p.curve(69.5, 56, 69, 58.5, 68, 61)
                p.line(32, 61)
                p.curve(31, 58.5, 30.5, 56, 30.5, 52.5)
                p.closeSubpath()
            },
        ]
    )

}
