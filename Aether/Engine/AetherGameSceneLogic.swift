import SpriteKit
import UIKit

/// SpriteKit 主游戏场景
final class AetherGameScene: SKScene {

    weak var gameDelegate: GameSceneDelegate?

    // 子节点
    private var spirit: SpiritNode!
    private var starfield: StarfieldNode!
    private var shardLayer = SKNode()
    private var effectLayer = SKNode()
    private var uiLayer = SKNode()
    private var shakeNode = SKNode()  // 用于震动的容器

    // 游戏状态
    private var engine = GameEngine()
    private var shards: [ShardNode] = []
    private var elapsedTime: TimeInterval = 0
    private var lastShardSpawn: TimeInterval = 0
    private var lastUpdateTime: TimeInterval = 0
    private var currentComboTier: ComboTier = .base
    private var shakeAmount: CGFloat = 0

    // 教程相关
    private var isTutorial = false
    private var tutorialTimer: TimeInterval = 0
    private var tutorialQueue: [(SpiritColor, TimeInterval)] = []
    private var tutorialLabel: SKLabelNode?
    private var tutorialCompleted = false

    // HUD
    private var scoreLabel: SKLabelNode?
    private var comboLabel: SKLabelNode?
    private var livesIndicator: [SKShapeNode] = []

    // MARK: - 生命周期

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        setupScene()
    }

    private func setupScene() {
        backgroundColor = UIColor(red: 0.02, green: 0.02, blue: 0.06, alpha: 1.0)
        physicsWorld.gravity = .zero

        addChild(shakeNode)
        shakeNode.addChild(starfield)
        shakeNode.addChild(shardLayer)
        shakeNode.addChild(effectLayer)
        addChild(uiLayer)
        starfield.setup(in: size)

        spirit = SpiritNode()
        spirit.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(spirit)

        setupHUD()
        updateLivesIndicator()
        spirit.setColor(engine.spiritColor)
        spirit.setComboTier(.base)

        if isTutorial {
            setupTutorial()
        }
    }

    // MARK: - HUD

    private func setupHUD() {
        scoreLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        scoreLabel?.fontSize = 36
        scoreLabel?.fontColor = .white
        scoreLabel?.position = CGPoint(x: size.width / 2, y: size.height - 60)
        scoreLabel?.text = "0"
        scoreLabel?.alpha = 0.9
        uiLayer.addChild(scoreLabel!)

        comboLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        comboLabel?.fontSize = 20
        comboLabel?.fontColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        comboLabel?.position = CGPoint(x: size.width / 2, y: size.height - 95)
        comboLabel?.text = ""
        comboLabel?.alpha = 0
        uiLayer.addChild(comboLabel!)
    }

    private func updateLivesIndicator() {
        livesIndicator.forEach { $0.removeFromParent() }
        livesIndicator.removeAll()

        let dotSize: CGFloat = 10
        let spacing: CGFloat = 18
        let totalWidth = CGFloat(3 - 1) * spacing
        for i in 0..<3 {
            let dot = SKShapeNode(circleOfRadius: dotSize)
            let x = size.width / 2 - totalWidth / 2 + CGFloat(i) * spacing
            dot.position = CGPoint(x: x, y: 40)
            dot.lineWidth = 2
            if i < engine.lives {
                dot.fillColor = UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)
                dot.strokeColor = UIColor(red: 1.0, green: 0.5, blue: 0.5, alpha: 1.0)
                dot.glowWidth = 8
            } else {
                dot.fillColor = .clear
                dot.strokeColor = UIColor(white: 0.3, alpha: 0.5)
                dot.glowWidth = 0
            }
            uiLayer.addChild(dot)
            livesIndicator.append(dot)
        }
    }

    // MARK: - 教程

    private func setupTutorial() {
        tutorialLabel = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        tutorialLabel?.fontSize = 18
        tutorialLabel?.fontColor = UIColor.white.withAlphaComponent(0.85)
        tutorialLabel?.position = CGPoint(x: size.width / 2, y: size.height / 2 + 120)
        tutorialLabel?.text = "点击屏幕切换颜色，匹配碎片！"
        tutorialLabel?.numberOfLines = 2
        uiLayer.addChild(tutorialLabel!)

        tutorialQueue = [
            (.cyan, 1.5),
            (.magenta, 3.5),
            (.yellow, 5.5),
        ]
        tutorialTimer = 0
        tutorialCompleted = false
    }

    // MARK: - 触摸

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !engine.isGameOver else { return }
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let third = size.width / 3
        let target: SpiritColor
        if location.x < third {
            target = .cyan
        } else if location.x < third * 2 {
            target = .magenta
        } else {
            target = .yellow
        }
        engine.setSpirit(target)
        spirit.setColor(target)
        HapticManager.impact(.light)
    }

    // MARK: - 更新循环

    override func update(_ currentTime: TimeInterval) {
        guard !engine.isGameOver else { return }

        if lastUpdateTime == 0 {
            lastShardSpawn = currentTime
            lastUpdateTime = currentTime
            return
        }

        let dt = currentTime - lastUpdateTime
        lastUpdateTime = currentTime
        elapsedTime += dt

        // 推进无敌时间
        engine.advanceInvincibility(by: dt)
        if spirit.isInvincible != engine.isInvincible {
            spirit.isInvincible = engine.isInvincible
        }

        if isTutorial && !tutorialCompleted {
            updateTutorial(dt: dt, currentTime: currentTime)
        } else {
            let speed = GameRules.shardSpeed(elapsedTime: elapsedTime)
            let interval = GameRules.spawnInterval(elapsedTime: elapsedTime)
            if currentTime - lastShardSpawn >= interval {
                spawnShard(speed: speed)
                lastShardSpawn = currentTime
            }
        }

        updateShards(dt: dt)
        updateShake()
    }

    private func updateTutorial(dt: TimeInterval, currentTime: TimeInterval) {
        tutorialTimer += dt
        if let next = tutorialQueue.first {
            if tutorialTimer >= next.1 {
                tutorialQueue.removeFirst()
                spawnShard(speed: 50, forcedColor: next.0)
            }
        } else if engine.absorbed >= 3 && tutorialLabel?.parent != nil {
            tutorialLabel?.removeFromParent()
            tutorialCompleted = true
            isTutorial = false
            lastShardSpawn = currentTime
        }
    }

    private func spawnShard(speed: CGFloat, forcedColor: SpiritColor? = nil) {
        let centerX = size.width / 2
        let centerY = size.height / 2
        let angle = CGFloat.random(in: 0..<(2 * .pi))
        let distance = max(size.width, size.height) / 2 + 50
        let startPos = CGPoint(
            x: centerX + cos(angle) * distance,
            y: centerY + sin(angle) * distance
        )
        let dx = centerX - startPos.x
        let dy = centerY - startPos.y
        let length = sqrt(dx * dx + dy * dy)

        let isGold = !isTutorial && Double.random(in: 0...1) < 0.05
        let color = forcedColor ?? SpiritColor.allCases.randomElement()!
        let actualSpeed = speed + CGFloat.random(in: -10...10)

        let shard = ShardNode(
            color: color,
            isGold: isGold,
            velocity: CGVector(dx: dx / length * actualSpeed, dy: dy / length * actualSpeed)
        )
        shard.position = startPos
        shardLayer.addChild(shard)
        shards.append(shard)
    }

    // MARK: - 碎片更新 & 碰撞

    private func updateShards(dt: TimeInterval) {
        let dtFloat = CGFloat(dt)
        let spiritPos = spirit.position
        let collisionRadius: CGFloat = spirit.radius + 14
        var toRemove: [ShardNode] = []

        for shard in shards {
            shard.position.x += shard.velocity.dx * dtFloat
            shard.position.y += shard.velocity.dy * dtFloat

            let dx = shard.position.x - spiritPos.x
            let dy = shard.position.y - spiritPos.y
            let distance = sqrt(dx * dx + dy * dy)

            if distance < collisionRadius {
                handleCollision(shard)
                toRemove.append(shard)
            } else if abs(shard.position.x - size.width / 2) > size.width ||
                      abs(shard.position.y - size.height / 2) > size.height {
                toRemove.append(shard)
            }
        }

        for shard in toRemove {
            shard.removeFromParent()
            if let idx = shards.firstIndex(where: { $0 === shard }) {
                shards.remove(at: idx)
            }
        }
    }

    // MARK: - 碰撞处理

    private func handleCollision(_ shard: ShardNode) {
        let prevScore = engine.score
        let prevLives = engine.lives
        let prevCombo = engine.combo

        engine.absorbShard(color: shard.color, gold: shard.isGold)

        let scoreDelta = engine.score - prevScore
        let matched = engine.lives == prevLives && engine.combo > prevCombo
        let isMismatch = engine.lives < prevLives

        if matched {
            let tier = GameRules.comboTier(for: engine.combo)
            if engine.combo == 3 || engine.combo == 5 || engine.combo == 10 || engine.combo == 15 || engine.combo == 25 {
                AudioManager.shared.playComboMilestone()
                HapticManager.notify(.success)
                showComboMilestone(engine.combo)
            } else {
                AudioManager.shared.playMatch(combo: engine.combo)
                HapticManager.impact(.light)
            }

            if tier != currentComboTier {
                currentComboTier = tier
                spirit.setComboTier(tier)
                updateComboLabel()
            }

            let particles = shard.isGold ?
                ParticleFactory.createGoldParticles(at: shard.position) :
                ParticleFactory.createAbsorbParticles(at: shard.position, color: shard.color.uiColor)
            effectLayer.addChild(particles)
            particles.run(SKAction.sequence([SKAction.wait(forDuration: 1.0), SKAction.removeFromParent()]))

            if engine.combo >= 15 && engine.combo % 5 == 0 {
                triggerEnergyBurst()
            }

            showFloatingScore(at: shard.position, value: scoreDelta,
                              color: shard.isGold ? .yellow : shard.color.uiColor)
        } else if isMismatch {
            AudioManager.shared.playMismatch()
            HapticManager.notify(.error)
            shake(amount: 12)
            showDamageOverlay()

            let particles = ParticleFactory.createImpactParticles(at: shard.position)
            effectLayer.addChild(particles)
            particles.run(SKAction.sequence([SKAction.wait(forDuration: 0.5), SKAction.removeFromParent()]))

            currentComboTier = .base
            spirit.setComboTier(.base)
            updateComboLabel()
            updateLivesIndicator()
        }

        scoreLabel?.text = "\(engine.score)"
        gameDelegate?.gameDidUpdate(score: engine.score, combo: engine.combo, lives: engine.lives)

        if engine.isGameOver {
            endGame()
        }
    }

    // MARK: - 特效

    private func showFloatingScore(at position: CGPoint, value: Int, color: UIColor) {
        let label = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        label.fontSize = 18
        label.fontColor = color
        label.text = "+\(value)"
        label.position = position
        label.alpha = 1.0
        effectLayer.addChild(label)

        let floatUp = SKAction.moveBy(x: 0, y: 40, duration: 0.6)
        let fadeOut = SKAction.fadeAlpha(to: 0, duration: 0.6)
        let group = SKAction.group([floatUp, fadeOut])
        label.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }

    private func updateComboLabel() {
        guard let label = comboLabel else { return }
        if engine.combo >= 3 {
            let tier = GameRules.comboTier(for: engine.combo)
            label.text = "×\(tier.multiplier)  \(engine.combo) COMBO"
            label.run(SKAction.sequence([
                SKAction.fadeIn(withDuration: 0.15),
                SKAction.scale(to: 1.2, duration: 0.1),
                SKAction.scale(to: 1.0, duration: 0.1)
            ]))
        } else {
            label.run(SKAction.fadeOut(withDuration: 0.2))
        }
    }

    private func showComboMilestone(_ combo: Int) {
        let label = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        label.fontSize = 48
        label.fontColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        label.text = "\(combo) COMBO!"
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 - 80)
        label.alpha = 0
        label.setScale(0.3)
        effectLayer.addChild(label)

        let appear = SKAction.group([
            SKAction.fadeIn(withDuration: 0.2),
            SKAction.scale(to: 1.0, duration: 0.2)
        ])
        appear.timingMode = .easeOut
        let hold = SKAction.wait(forDuration: 0.5)
        let disappear = SKAction.group([
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.moveBy(x: 0, y: 30, duration: 0.3)
        ])
        label.run(SKAction.sequence([appear, hold, disappear, SKAction.removeFromParent()]))
    }

    private func showDamageOverlay() {
        let overlay = SKShapeNode(rect: CGRect(origin: .zero, size: size))
        overlay.fillColor = UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 0.3)
        overlay.strokeColor = .clear
        overlay.alpha = 0
        effectLayer.addChild(overlay)

        let flash = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.6, duration: 0.1),
            SKAction.fadeAlpha(to: 0, duration: 0.3),
            SKAction.removeFromParent()
        ])
        overlay.run(flash)
    }

    private func triggerEnergyBurst() {
        let burst = ParticleFactory.createBurstParticles(
            at: spirit.position,
            color: engine.spiritColor.uiColor,
            count: 60
        )
        effectLayer.addChild(burst)
        burst.run(SKAction.sequence([SKAction.wait(forDuration: 1.5), SKAction.removeFromParent()]))

        let burstRadius: CGFloat = 150
        let toRemove = shards.filter { shard in
            let dx = shard.position.x - spirit.position.x
            let dy = shard.position.y - spirit.position.y
            return sqrt(dx * dx + dy * dy) < burstRadius
        }
        for shard in toRemove {
            let particles = ParticleFactory.createAbsorbParticles(at: shard.position, color: shard.color.uiColor)
            effectLayer.addChild(particles)
            particles.run(SKAction.sequence([SKAction.wait(forDuration: 0.8), SKAction.removeFromParent()]))
            shard.removeFromParent()
            if let idx = shards.firstIndex(where: { $0 === shard }) {
                shards.remove(at: idx)
            }
        }
        shake(amount: 8)
    }

    // MARK: - 屏幕震动

    private func shake(amount: CGFloat) {
        shakeAmount = max(shakeAmount, amount)
    }

    private func updateShake() {
        guard shakeAmount > 0.1 else {
            shakeAmount = 0
            shakeNode.position = .zero
            return
        }
        let shakeX = CGFloat.random(in: -shakeAmount...shakeAmount)
        let shakeY = CGFloat.random(in: -shakeAmount...shakeAmount)
        shakeNode.position = CGPoint(x: shakeX, y: shakeY)
        shakeAmount *= 0.85
    }

    // MARK: - 控制

    func setTutorialMode(_ enabled: Bool) {
        isTutorial = enabled
    }

    func restartGame() {
        shards.forEach { $0.removeFromParent() }
        shards.removeAll()
        effectLayer.removeAllChildren()
        engine = GameEngine()
        elapsedTime = 0
        lastUpdateTime = 0
        currentComboTier = .base
        spirit.setColor(.cyan)
        spirit.setComboTier(.base)
        spirit.isInvincible = false
        updateLivesIndicator()
        scoreLabel?.text = "0"
        comboLabel?.text = ""
        comboLabel?.alpha = 0
        gameDelegate?.gameDidUpdate(score: 0, combo: 0, lives: 3)
    }

    private func endGame() {
        AudioManager.shared.playGameOver()
        HapticManager.notify(.error)
        let burst = ParticleFactory.createBurstParticles(
            at: spirit.position,
            color: engine.spiritColor.uiColor,
            count: 80
        )
        effectLayer.addChild(burst)
        spirit.run(SKAction.sequence([
            SKAction.scale(to: 0, duration: 0.3),
            SKAction.hide()
        ]))
        burst.run(SKAction.sequence([SKAction.wait(forDuration: 2.0), SKAction.removeFromParent()]))
        gameDelegate?.gameDidEnd(score: engine.score, maxCombo: engine.maxCombo, absorbed: engine.absorbed)
    }

    // MARK: - 初始化

    override init(size: CGSize) {
        super.init(size: size)
        starfield = StarfieldNode()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
