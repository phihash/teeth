import CoreGraphics

// 内側の角丸は外側より小さくして、入れ子の角が平行に見えるようにする(m の中に xs)
enum Radius {
    static let xs: CGFloat = 6
    static let m: CGFloat = 14
    static let sheet: CGFloat = 40
}
