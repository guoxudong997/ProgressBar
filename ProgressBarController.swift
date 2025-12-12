//
//  ProgressBarController.swift
//  Swift_SJG_APP
//
//  Created by 华博-技术支撑 on 2025/8/12.
//

import UIKit

class ProgressBarController: UIViewController {

    private var customProgressBar: VideoProgressBar!
    private var isBuffering = true
    private var playbackTimer: Timer?
    
    
//    override var isInteractivePopGestureEnabled: Bool{
//        return false
//    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupUI()
        simulateBuffering()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
//        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }
    
    deinit {
        playbackTimer?.invalidate()
        print("ProgressBarController deinit, timer invalidated.")
    }
    
    private func setupUI() {

        customProgressBar = VideoProgressBar(frame: CGRect(x: 20, y: 200, width: view.bounds.width - 40, height: 4))
        view.addSubview(customProgressBar)
        
        let reloadButton = UIButton(type: .system)
        reloadButton.setTitle("重新加载", for: .normal)
        reloadButton.frame = CGRect(x: 20, y: 400, width: 120, height: 44)
        reloadButton.addTarget(self, action: #selector(simulateBuffering), for: .touchUpInside)
        view.addSubview(reloadButton)
    }
    
    @objc private func simulateBuffering() {
        playbackTimer?.invalidate()
        isBuffering = true

        print("开始加载...")
        customProgressBar.startLoading()
        customProgressBar.updateProgress(to: 0)
        customProgressBar.updateBuffer(to: 0)
        
        // 模拟5秒的网络加载缓冲时间
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            guard let self = self else { return }
            
            self.isBuffering = false
            self.customProgressBar.finishLoading()
            self.startPlaybackSimulation()
        }
    }
    
    // 播放模拟
    private func startPlaybackSimulation() {

        playbackTimer?.invalidate()
        
        var currentProgress: CGFloat = 0.0
        
        // 每 0.1 秒触发一次模拟视频加载
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            currentProgress += 0.005
            if currentProgress >= 1.0 {
                currentProgress = 1.0
                timer.invalidate()
                print("播放模拟结束")
            }
            self.customProgressBar.updateProgress(to: currentProgress)
            let bufferProgress = min(currentProgress + 0.15, 1.0)
            self.customProgressBar.updateBuffer(to: bufferProgress)
        }
    }
}
