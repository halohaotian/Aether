import SpriteKit
import UIKit

// MARK: - 游戏代理

protocol GameSceneDelegate: AnyObject {
    func gameDidUpdate(score: Int, combo: Int, lives: Int)
    func gameDidEnd(score: Int, maxCombo: Int, absorbed: Int)
}

// MARK: - 灵体节点

/// 玩家控制的灵体 — 中心位置，颜色可切换
final class SpiritNode: SKShapeNode {
    let radius: CGFloat = 28

    var currentColor: SpiritColor = .cyan {
        didSet { applyColor() }
    }

    var isInvincible: Bool = false {
        didSet { applyColor() }
    }

    private var glowNode: SKShapeNode!
    private var innerNode: SKShapeNode!
    private var pulseAction: SKAction?

    override init() {
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setup()
    }

    private func setup() {
        glowNode = SKShapeNode(circleOfRadius: radius + 12)
        glowNode.fillColor = .clear
        glowNode.strokeColor = currentColor.uiColor.withAlphaComponent(0.3)
        glowNode.lineWidth = 8
        glowNode.glowWidth = 20
        glowNode.alpha = 0.6
        addChild(glowNode)

        innerNode = SKShapeNode(circleOfRadius: radius)
        innerNode.fillColor = currentColor.uiColor
        innerNode.strokeColor = currentColor.glowColor
        innerNode.lineWidth = 3
        innerNode.glowWidth = 15
        addChild(innerNode)

        applyColor()

        let scaleUp = SKAction.scale(to: 1.08, duration: 0.8)
        scaleUp.timingMode = .easeInEaseOut
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.8)
        scaleDown.timingMode = .easeInEaseOut
        pulseAction = SKAction.repeatForever(SKAction.sequence([scaleUp, scaleDown]))
        run(pulseAction!)
    }

    private func applyColor() {
        let baseColor = currentColor.uiColor
        let glowColor = currentColor.glowColor

        if isInvincible {
            let flash = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.3, duration: 0.08),
                SKAction.fadeAlpha(to: 1.0, duration: 0.08)
            ])
            innerNode.run(flash)
        }

        innerNode.fillColor = baseColor
        innerNode.strokeColor = glowColor
        glowNode.strokeColor = baseColor.withAlphaComponent(0.3)
    }

    func setColor(_ color: SpiritColor) {
        if currentColor != color {
            currentColor = color
            let pop = SKAction.sequence([
                SKAction.scale(to: 1.3, duration: 0.08),
                SKAction.scale(to: 1.0, duration: 0.12)
            ])
            pop.timingMode = .easeOut
            innerNode.run(pop)
        }
    }

    func setComboTier(_ tier: ComboTier) {
        let glowRadiusOffset: CGFloat
        switch tier {
        case .base: glowRadiusOffset = 12
        case .tier1: glowRadiusOffset = 16
        case .tier2: glowRadiusOffset = 22
        case .tier3: glowRadiusOffset = 30
        case .tier4: glowRadiusOffset = 40
        }
        let newGlow = SKShapeNode(circleOfRadius: radius + glowRadiusOffset)
        newGlow.fillColor = .clear
        newGlow.strokeColor = currentColor.uiColor.withAlphaComponent(0.2)
        newGlow.lineWidth = 8
        newGlow.glowWidth = 25
        newGlow.alpha = 0.6

        glowNode.removeFromParent()
        glowNode = newGlow
        addChild(glowNode)
    }
}

// MARK: - 碎片节点

final class ShardNode: SKNode {
    let color: SpiritColor
    let isGold: Bool
    private(set) var size: CGFloat
    private var shapeNode: SKShapeNode!
    private(set) var velocity: CGVector

    init(color: SpiritColor, isGold: Bool = false, velocity: CGVector) {
        self.color = color
        self.isGold = isGold
        self.size = isGold ? 18 : 14
        self.velocity = velocity
        super.init()
        setupShape()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    private func setupShape() {
        if isGold {
            let path = createStarPath(points: 6, innerRadius: size * 0.5, outerRadius: size)
            shapeNode = SKShapeNode(path: path)
            shapeNode.fillColor = UIColor(red: 1.0, green: 0.72, blue: 0.0, alpha: 1.0)
            shapeNode.strokeColor = UIColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1.0)
            shapeNode.lineWidth = 2
            shapeNode.glowWidth = 12
            let rotate = SKAction.repeatForever(SKAction.rotate(byAngle: .pi * 2, duration: 2.0))
            shapeNode.run(rotate)
        } else {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: size))
            path.addLine(to: CGPoint(x: size * 0.7, y: 0))
            path.addLine(to: CGPoint(x: 0, y: -size))
            path.addLine(to: CGPoint(x: -size * 0.7, y: 0))
            path.closeSubpath()

            shapeNode = SKShapeNode(path: path)
            shapeNode.fillColor = color.uiColor
            shapeNode.strokeColor = color.glowColor
            shapeNode.lineWidth = 2
            shapeNode.glowWidth = 10
            let wiggle = SKAction.sequence([
                SKAction.rotate(byAngle: 0.3, duration: 0.5),
                SKAction.rotate(byAngle: -0.3, duration: 0.5)
            ])
            shapeNode.run(SKAction.repeatForever(wiggle))
        }
        addChild(shapeNode)
    }

    private func createStarPath(points: Int, innerRadius: CGFloat, outerRadius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let totalPoints = points * 2
        for i in 0..<totalPoints {
            let angle = (CGFloat(i) / CGFloat(totalPoints)) * .pi * 2 - .pi / 2
            let r = i % 2 == 0 ? outerRadius : innerRadius
            let x = cos(angle) * r
            let y = sin(angle) * r
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - 背景星空

final class StarfieldNode: SKNode {
    func setup(in size: CGSize, starCount: Int = 60) {
        removeAllChildren()
        for _ in 0..<starCount {
            let radius = CGFloat.random(in: 0.5...2.0)
            let star = SKShapeNode(circleOfRadius: radius)
            let brightness = CGFloat.random(in: 0.3...0.8)
            star.fillColor = UIColor.white.withAlphaComponent(brightness)
            star.strokeColor = .clear
            star.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height)
            )
            let twinkle = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.3, duration: CGFloat.random(in: 1.0...3.0)),
                SKAction.fadeAlpha(to: brightness, duration: CGFloat.random(in: 1.0...3.0))
            ])
            star.run(SKAction.repeatForever(twinkle))
            addChild(star)
        }
    }
}

// MARK: - 粒子纹理工厂

final class ParticleFactory {
    static func makeCircleTexture(color: UIColor) -> SKTexture {
        let size = CGSize(width: 16, height: 16)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            color.setFill()
            ctx.cgContext.fillEllipse(in: CGRect(origin: .zero, size: size))
        }
        return SKTexture(image: image)
    }

    static func createAbsorbParticles(at position: CGPoint, color: UIColor) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = makeCircleTexture(color: color)
        emitter.position = position
        emitter.particleBirthRate = 300
        emitter.numParticlesToEmit = 12
        emitter.particleLifetime = 0.5
        emitter.particleLifetimeRange = 0.2
        emitter.particleSpeed = 120
        emitter.particleSpeedRange = 60
        emitter.particleAlpha = 0.9
        emitter.particleAlphaSpeed = -2.0
        emitter.particleScale = 0.6
        emitter.particleScaleRange = 0.3
        emitter.particleScaleSpeed = -1.2
        emitter.emissionAngle = 0
        emitter.emissionAngleRange = .pi * 2
        return emitter
    }

    static func createGoldParticles(at position: CGPoint) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = makeCircleTexture(color: UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0))
        emitter.position = position
        emitter.particleBirthRate = 500
        emitter.numParticlesToEmit = 25
        emitter.particleLifetime = 0.8
        emitter.particleLifetimeRange = 0.3
        emitter.particleSpeed = 200
        emitter.particleSpeedRange = 80
        emitter.particleAlpha = 1.0
        emitter.particleAlphaSpeed = -1.5
        emitter.particleScale = 0.8
        emitter.particleScaleRange = 0.4
        emitter.particleScaleSpeed = -1.0
        emitter.emissionAngle = 0
        emitter.emissionAngleRange = .pi * 2
        return emitter
    }

    static func createImpactParticles(at position: CGPoint) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = makeCircleTexture(color: UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0))
        emitter.position = position
        emitter.particleBirthRate = 200
        emitter.numParticlesToEmit = 15
        emitter.particleLifetime = 0.4
        emitter.particleSpeed = 150
        emitter.particleSpeedRange = 50
        emitter.particleAlpha = 0.8
        emitter.particleAlphaSpeed = -2.5
        emitter.particleScale = 0.5
        emitter.particleScaleRange = 0.2
        emitter.emissionAngle = 0
        emitter.emissionAngleRange = .pi * 2
        return emitter
    }

    static func createBurstParticles(at position: CGPoint, color: UIColor, count: Int = 40) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = makeCircleTexture(color: color)
        emitter.position = position
        emitter.particleBirthRate = 800
        emitter.numParticlesToEmit = count
        emitter.particleLifetime = 0.8
        emitter.particleSpeed = 300
        emitter.particleSpeedRange = 120
        emitter.particleAlpha = 1.0
        emitter.particleAlphaSpeed = -1.5
        emitter.particleScale = 1.0
        emitter.particleScaleSpeed = -1.2
        emitter.emissionAngle = 0
        emitter.emissionAngleRange = .pi * 2
        return emitter
    }
}
