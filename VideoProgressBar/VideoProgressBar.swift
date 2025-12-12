//
//  VideoProgressBar.swift
//  Swift_SJG_APP
//
//  Created by 华博-技术支撑 on 2025/8/12.
//

import UIKit

class VideoProgressBar: UIView {

    // MARK: - 自定义颜色
    var trackColor: UIColor = UIColor.gray.withAlphaComponent(0.4) {
        didSet { trackLayer.backgroundColor = trackColor.cgColor }
    }
    var bufferColor: UIColor = UIColor.gray.withAlphaComponent(0.7) {
        didSet { bufferLayer.backgroundColor = bufferColor.cgColor }
    }
    var progressColor: UIColor = .white {
        didSet {
            progressLayer.backgroundColor = progressColor.cgColor
            loadingLayer.backgroundColor = progressColor.cgColor
        }
    }
    
    // MARK: - Private
    private let trackLayer = CALayer()
    private let bufferLayer = CALayer()
    private let progressLayer = CALayer()
    private let loadingLayer = CALayer() // 专门用于加载动画的图层

    private var currentProgress: CGFloat = 0
    private var currentBuffer: CGFloat = 0
    
    private let loadingAnimationKey = "loadingAnimation"

    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }

    private func setupLayers() {
        
        layer.cornerRadius = bounds.height / 2
        layer.masksToBounds = true

        trackLayer.backgroundColor = trackColor.cgColor
        layer.addSublayer(trackLayer)

        //缓冲
        bufferLayer.backgroundColor = bufferColor.cgColor
        layer.addSublayer(bufferLayer)
        
        //播放进度
        progressLayer.backgroundColor = progressColor.cgColor
        layer.addSublayer(progressLayer)
        
        //加载动画
        loadingLayer.backgroundColor = progressColor.cgColor
        loadingLayer.isHidden = true
        layer.addSublayer(loadingLayer)
    }

    // MARK: - Layout
    override func layoutSubviews() {
        super.layoutSubviews()
        trackLayer.frame = bounds
        updateBufferFrame()
        updateProgressFrame()
        loadingLayer.frame = CGRect(x: 0, y: 0, width: bounds.width / 1.5, height: bounds.height)
        loadingLayer.position = CGPoint(x: bounds.midX, y: bounds.midY)
        
        if !loadingLayer.isHidden && loadingLayer.animation(forKey: loadingAnimationKey) == nil {
            startLoadingAnimation()
        }
    }
    
    // MARK: - Public Methods
    
    /// 开始加载动画
    public func startLoading() {
        progressLayer.isHidden = true
        bufferLayer.isHidden = true
        loadingLayer.isHidden = false
        startLoadingAnimation()
    }
    
    /// 结束加载动画
    public func finishLoading() {
        
        UIView.transition(with: self, duration: 0.3, options: .transitionCrossDissolve, animations: {
            self.loadingLayer.isHidden = true
            self.progressLayer.isHidden = false
            self.bufferLayer.isHidden = false
        }) { (finished) in
            if finished {
                self.loadingLayer.removeAllAnimations()
            }
        }

    }
    
    /// 更新播放进度 (0.0 to 1.0)
    /// - Parameters:
    ///   - progress: 播放进度值
    ///   - animated: 是否需要动画效果
    public func updateProgress(to progress: CGFloat, animated: Bool = true) {
        currentProgress = max(0, min(1, progress)) // 保证值在 0-1 之间
        
        let updateAction = {
            self.updateProgressFrame()
        }
        
        if animated {
            UIView.animate(withDuration: 0.25, animations: updateAction)
        } else {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            updateAction()
            CATransaction.commit()
        }
    }

    /// 更新缓冲进度 (0.0 to 1.0)
    public func updateBuffer(to buffer: CGFloat) {
        currentBuffer = max(0, min(1, buffer))
        
        UIView.animate(withDuration: 0.25) {
            self.updateBufferFrame()
        }
    }
    
    // MARK: - private Methods

    private func startLoadingAnimation() {
        loadingLayer.removeAllAnimations()

        let animation = CABasicAnimation(keyPath: "transform.scale.x")
        animation.fromValue = 0.0
        animation.toValue = 1.0
        animation.duration = 0.8
        animation.repeatCount = .infinity
        animation.autoreverses = true
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        loadingLayer.bounds.size.width = bounds.width / 1.5
        loadingLayer.add(animation, forKey: loadingAnimationKey)
    }
    
    private func updateProgressFrame() {
        progressLayer.frame = CGRect(x: 0, y: 0, width: bounds.width * currentProgress, height: bounds.height)
    }
    
    private func updateBufferFrame() {
        bufferLayer.frame = CGRect(x: 0, y: 0, width: bounds.width * currentBuffer, height: bounds.height)
    }
}


