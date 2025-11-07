//
//  ViewController.swift
//  Music player
//
//  Created by Абылайхан Бегимкулов on 07.11.2025.
//

import UIKit
import AVFoundation
import MediaPlayer

class ViewController: UIViewController, AVAudioPlayerDelegate {

    // Background
    private let backgroundImageView = UIImageView()
    private let darkOverlay = UIView()
    
    // Top Bar
    private let backButton = UIButton(type: .system)
    private let moreButton = UIButton(type: .system)
    
    // Artwork
    private let artworkContainerView = UIView()
    private let artworkImageView = UIImageView()
    
    // Track Info
    private let trackTitleLabel = UILabel()
    private let artistLabel = UILabel()
    
    // Action Buttons
    private let likeButton = UIButton(type: .system)
    
    // Progress
    private let progressSlider = UISlider()
    private let currentTimeLabel = UILabel()
    private let remainingTimeLabel = UILabel()
    
    // Controls
    private let playPauseButton = UIButton(type: .system)
    private let previousButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let shuffleButton = UIButton(type: .system)
    private let repeatButton = UIButton(type: .system)
    
    // Bottom Actions
    private let devicesButton = UIButton(type: .system)
    private let queueButton = UIButton(type: .system)
    
    // Player state
    private var player: AVAudioPlayer?
    private var playlist: [URL] = []
    private var currentTrackIndex = 0
    private var playbackTimer: Timer?
    private var isShuffleOn = false
    private var repeatMode: RepeatMode = .off
    private var isLiked = false
    
    private enum RepeatMode {
        case off, one, all
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAudioSession()
        setupRemoteControls()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.loadTracksFromBundle()
            if let count = self?.playlist.count, count > 0 {
                self?.loadTrack(at: 0)
            }
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        
        // Background image with blur
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)
        
        // Dark overlay gradient
        darkOverlay.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(darkOverlay)
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.black.withAlphaComponent(0.3).cgColor,
            UIColor.black.withAlphaComponent(0.7).cgColor,
            UIColor.black.cgColor
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        darkOverlay.layer.addSublayer(gradientLayer)
        DispatchQueue.main.async {
            gradientLayer.frame = self.view.bounds
        }
        
        // Top bar
        setupTopBar()
        
        // Artwork
        setupArtwork()
        
        // Track info
        setupTrackInfo()
        
        // Action buttons
        setupActionButtons()
        
        // Progress
        setupProgress()
        
        // Controls
        setupControls()
        
        // Bottom actions
        setupBottomActions()
        
        setupConstraints()
    }
    
    private func setupTopBar() {
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        
        backButton.setImage(UIImage(systemName: "chevron.down", withConfiguration: config), for: .normal)
        backButton.tintColor = .white
        backButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backButton)
        
        moreButton.setImage(UIImage(systemName: "ellipsis", withConfiguration: config), for: .normal)
        moreButton.tintColor = .white
        moreButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(moreButton)
    }
    
    private func setupArtwork() {
        artworkContainerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(artworkContainerView)
        
        artworkImageView.contentMode = .scaleAspectFill
        artworkImageView.clipsToBounds = true
        artworkImageView.layer.cornerRadius = 8
        artworkImageView.backgroundColor = .darkGray
        artworkImageView.translatesAutoresizingMaskIntoConstraints = false
        artworkImageView.accessibilityIdentifier = "albumImageView"
        
        // Shadow
        artworkImageView.layer.shadowColor = UIColor.black.cgColor
        artworkImageView.layer.shadowOpacity = 0.5
        artworkImageView.layer.shadowOffset = CGSize(width: 0, height: 10)
        artworkImageView.layer.shadowRadius = 20
        
        artworkContainerView.addSubview(artworkImageView)
    }
    
    private func setupTrackInfo() {
        trackTitleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        trackTitleLabel.textColor = .white
        trackTitleLabel.textAlignment = .left
        trackTitleLabel.numberOfLines = 1
        trackTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        trackTitleLabel.accessibilityIdentifier = "trackTitleLabel"
        view.addSubview(trackTitleLabel)
        
        artistLabel.font = .systemFont(ofSize: 16, weight: .medium)
        artistLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        artistLabel.textAlignment = .left
        artistLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(artistLabel)
    }
    
    private func setupActionButtons() {
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        
        likeButton.setImage(UIImage(systemName: "heart", withConfiguration: config), for: .normal)
        likeButton.tintColor = .white
        likeButton.translatesAutoresizingMaskIntoConstraints = false
        likeButton.addTarget(self, action: #selector(likeTapped), for: .touchUpInside)
        view.addSubview(likeButton)
    }
    
    private func setupProgress() {
        progressSlider.minimumValue = 0
        progressSlider.maximumValue = 1
        progressSlider.minimumTrackTintColor = .white
        progressSlider.maximumTrackTintColor = UIColor.white.withAlphaComponent(0.3)
        progressSlider.translatesAutoresizingMaskIntoConstraints = false
        progressSlider.accessibilityIdentifier = "seekSlider"
        
        let thumbImage = createCircleImage(diameter: 4, color: .white)
        progressSlider.setThumbImage(thumbImage, for: .normal)
        progressSlider.setThumbImage(createCircleImage(diameter: 12, color: .white), for: .highlighted)
        
        progressSlider.addTarget(self, action: #selector(sliderValueChanged), for: .valueChanged)
        progressSlider.addTarget(self, action: #selector(sliderTouchEnded), for: [.touchUpInside, .touchUpOutside])
        view.addSubview(progressSlider)
        
        currentTimeLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        currentTimeLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        currentTimeLabel.text = "0:00"
        currentTimeLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(currentTimeLabel)
        
        remainingTimeLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        remainingTimeLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        remainingTimeLabel.text = "0:00"
        remainingTimeLabel.textAlignment = .right
        remainingTimeLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(remainingTimeLabel)
    }
    
    private func setupControls() {
        let smallConfig = UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)
        let mediumConfig = UIImage.SymbolConfiguration(pointSize: 30, weight: .semibold)
        let playConfig = UIImage.SymbolConfiguration(pointSize: 50, weight: .bold)
        
        shuffleButton.setImage(UIImage(systemName: "shuffle", withConfiguration: smallConfig), for: .normal)
        shuffleButton.tintColor = UIColor.white.withAlphaComponent(0.7)
        shuffleButton.translatesAutoresizingMaskIntoConstraints = false
        shuffleButton.accessibilityIdentifier = "shuffleButton"
        shuffleButton.addTarget(self, action: #selector(shuffleTapped), for: .touchUpInside)
        view.addSubview(shuffleButton)
        
        previousButton.setImage(UIImage(systemName: "backward.fill", withConfiguration: mediumConfig), for: .normal)
        previousButton.tintColor = .white
        previousButton.translatesAutoresizingMaskIntoConstraints = false
        previousButton.accessibilityIdentifier = "prevButton"
        previousButton.addTarget(self, action: #selector(previousTapped), for: .touchUpInside)
        view.addSubview(previousButton)
        
        playPauseButton.setImage(UIImage(systemName: "play.circle.fill", withConfiguration: playConfig), for: .normal)
        playPauseButton.tintColor = .white
        playPauseButton.translatesAutoresizingMaskIntoConstraints = false
        playPauseButton.accessibilityIdentifier = "playPauseButton"
        playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)
        view.addSubview(playPauseButton)
        
        nextButton.setImage(UIImage(systemName: "forward.fill", withConfiguration: mediumConfig), for: .normal)
        nextButton.tintColor = .white
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        nextButton.accessibilityIdentifier = "nextButton"
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        view.addSubview(nextButton)
        
        repeatButton.setImage(UIImage(systemName: "repeat", withConfiguration: smallConfig), for: .normal)
        repeatButton.tintColor = UIColor.white.withAlphaComponent(0.7)
        repeatButton.translatesAutoresizingMaskIntoConstraints = false
        repeatButton.accessibilityIdentifier = "repeatButton"
        repeatButton.addTarget(self, action: #selector(repeatTapped), for: .touchUpInside)
        view.addSubview(repeatButton)
    }
    
    private func setupBottomActions() {
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        
        devicesButton.setImage(UIImage(systemName: "hifispeaker", withConfiguration: config), for: .normal)
        devicesButton.tintColor = .white
        devicesButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(devicesButton)
        
        queueButton.setImage(UIImage(systemName: "list.bullet", withConfiguration: config), for: .normal)
        queueButton.tintColor = .white
        queueButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(queueButton)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Background
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            darkOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            darkOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            darkOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            darkOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Top bar
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            
            moreButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            moreButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            moreButton.widthAnchor.constraint(equalToConstant: 44),
            moreButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Artwork
            artworkContainerView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 24),
            artworkContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            artworkContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            artworkContainerView.heightAnchor.constraint(equalTo: artworkContainerView.widthAnchor),
            
            artworkImageView.topAnchor.constraint(equalTo: artworkContainerView.topAnchor),
            artworkImageView.leadingAnchor.constraint(equalTo: artworkContainerView.leadingAnchor),
            artworkImageView.trailingAnchor.constraint(equalTo: artworkContainerView.trailingAnchor),
            artworkImageView.bottomAnchor.constraint(equalTo: artworkContainerView.bottomAnchor),
            
            // Track info
            trackTitleLabel.topAnchor.constraint(equalTo: artworkContainerView.bottomAnchor, constant: 32),
            trackTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            trackTitleLabel.trailingAnchor.constraint(equalTo: likeButton.leadingAnchor, constant: -12),
            
            artistLabel.topAnchor.constraint(equalTo: trackTitleLabel.bottomAnchor, constant: 6),
            artistLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            artistLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            likeButton.centerYAnchor.constraint(equalTo: trackTitleLabel.centerYAnchor),
            likeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            likeButton.widthAnchor.constraint(equalToConstant: 44),
            likeButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Progress
            progressSlider.topAnchor.constraint(equalTo: artistLabel.bottomAnchor, constant: 24),
            progressSlider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            progressSlider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            currentTimeLabel.topAnchor.constraint(equalTo: progressSlider.bottomAnchor, constant: 8),
            currentTimeLabel.leadingAnchor.constraint(equalTo: progressSlider.leadingAnchor),
            
            remainingTimeLabel.topAnchor.constraint(equalTo: progressSlider.bottomAnchor, constant: 8),
            remainingTimeLabel.trailingAnchor.constraint(equalTo: progressSlider.trailingAnchor),
            
            // Controls
            playPauseButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            playPauseButton.topAnchor.constraint(equalTo: currentTimeLabel.bottomAnchor, constant: 24),
            
            previousButton.trailingAnchor.constraint(equalTo: playPauseButton.leadingAnchor, constant: -32),
            previousButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
            
            nextButton.leadingAnchor.constraint(equalTo: playPauseButton.trailingAnchor, constant: 32),
            nextButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
            
            shuffleButton.trailingAnchor.constraint(equalTo: previousButton.leadingAnchor, constant: -24),
            shuffleButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
            
            repeatButton.leadingAnchor.constraint(equalTo: nextButton.trailingAnchor, constant: 24),
            repeatButton.centerYAnchor.constraint(equalTo: playPauseButton.centerYAnchor),
            
            // Bottom actions
            devicesButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            devicesButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            
            queueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            queueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
        ])
    }
    
    private func createCircleImage(diameter: CGFloat, color: UIColor) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(CGSize(width: diameter, height: diameter), false, 0)
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor(color.cgColor)
        context?.fillEllipse(in: CGRect(x: 0, y: 0, width: diameter, height: diameter))
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image ?? UIImage()
    }

    private func loadTracksFromBundle() {
        let extensions = ["mp3", "m4a", "wav", "aac", "caf"]
        var allTracks: [URL] = []
        
        for ext in extensions {
            if let urls = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: "tracks") {
                allTracks.append(contentsOf: urls)
            }
        }
        
        if allTracks.isEmpty {
            for ext in extensions {
                if let urls = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: nil) {
                    allTracks.append(contentsOf: urls)
                }
            }
        }
        
        if allTracks.isEmpty {
            let fileManager = FileManager.default
            if let resourcePath = Bundle.main.resourcePath {
                let paths = [(resourcePath as NSString).appendingPathComponent("tracks"), resourcePath]
                for searchPath in paths {
                    if fileManager.fileExists(atPath: searchPath) {
                        if let contents = try? fileManager.contentsOfDirectory(atPath: searchPath) {
                            for file in contents {
                                let fileURL = URL(fileURLWithPath: searchPath).appendingPathComponent(file)
                                if extensions.contains(fileURL.pathExtension.lowercased()) {
                                    allTracks.append(fileURL)
                                }
                            }
                            if !allTracks.isEmpty { break }
                        }
                    }
                }
            }
        }
        
        playlist = allTracks.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }

    private func loadTrack(at index: Int) {
        guard playlist.indices.contains(index) else { return }
        currentTrackIndex = index
        let url = playlist[index]
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.prepareToPlay()
            updateUI()
            updateNowPlayingInfo()
        } catch {
            print("❌ Error: \(error)")
        }
    }
    
    private func updateUI() {
        guard player != nil else { return }
        
        let trackName = playlist[currentTrackIndex].deletingPathExtension().lastPathComponent
        trackTitleLabel.text = trackName
        artistLabel.text = "Artist"
        
        loadArtwork(for: trackName)
        remainingTimeLabel.text = formatTime(player?.duration ?? 0)
    }
    
    private func loadArtwork(for trackName: String) {
        let audioURL = playlist[currentTrackIndex]
        let audioDir = audioURL.deletingLastPathComponent()
        var found = false
        
        for ext in ["jpg", "jpeg", "png"] {
            let artworkURL = audioDir.appendingPathComponent(trackName).appendingPathExtension(ext)
            if FileManager.default.fileExists(atPath: artworkURL.path),
               let data = try? Data(contentsOf: artworkURL),
               let image = UIImage(data: data) {
                setArtwork(image)
                found = true
                break
            }
        }
        
        if !found {
            let placeholder = createGradientPlaceholder(for: trackName)
            setArtwork(placeholder)
        }
    }
    
    private func setArtwork(_ image: UIImage) {
        UIView.transition(with: artworkImageView, duration: 0.4, options: .transitionCrossDissolve) {
            self.artworkImageView.image = image
        }
        
        UIView.transition(with: backgroundImageView, duration: 0.8, options: .transitionCrossDissolve) {
            self.backgroundImageView.image = image
        }
    }
    
    private func createGradientPlaceholder(for title: String) -> UIImage {
        let colors: [[UIColor]] = [
            [UIColor(red: 0.3, green: 0.4, blue: 0.7, alpha: 1), UIColor(red: 0.1, green: 0.2, blue: 0.4, alpha: 1)],
            [UIColor(red: 0.7, green: 0.3, blue: 0.4, alpha: 1), UIColor(red: 0.4, green: 0.1, blue: 0.2, alpha: 1)],
            [UIColor(red: 0.4, green: 0.7, blue: 0.3, alpha: 1), UIColor(red: 0.2, green: 0.4, blue: 0.1, alpha: 1)],
            [UIColor(red: 0.7, green: 0.6, blue: 0.3, alpha: 1), UIColor(red: 0.4, green: 0.3, blue: 0.1, alpha: 1)]
        ]
        
        let pair = colors[abs(title.hash) % colors.count]
        let size = CGSize(width: 600, height: 600)
        
        return UIGraphicsImageRenderer(size: size).image { ctx in
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                    colors: [pair[0].cgColor, pair[1].cgColor] as CFArray,
                                    locations: [0, 1])!
            ctx.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            
            if let icon = UIImage(systemName: "music.note")?.withConfiguration(
                UIImage.SymbolConfiguration(pointSize: 150, weight: .thin)) {
                UIColor.white.withAlphaComponent(0.25).setFill()
                icon.draw(in: CGRect(x: 225, y: 225, width: 150, height: 150), blendMode: .normal, alpha: 0.25)
            }
        }
    }

    @objc private func playPauseTapped() {
        guard let player = player else { return }
        
        if player.isPlaying {
            player.pause()
            playbackTimer?.invalidate()
        } else {
            player.play()
            startTimer()
        }
        
        UIView.animate(withDuration: 0.1) {
            self.playPauseButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        } completion: { _ in
            UIView.animate(withDuration: 0.1) {
                self.playPauseButton.transform = .identity
            }
        }
        
        updatePlayPauseButton(isPlaying: player.isPlaying)
        updateNowPlayingInfo()
    }
    
    @objc private func likeTapped() {
        isLiked.toggle()
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        let imageName = isLiked ? "heart.fill" : "heart"
        likeButton.setImage(UIImage(systemName: imageName, withConfiguration: config), for: .normal)
        likeButton.tintColor = isLiked ? UIColor(red: 0.12, green: 0.73, blue: 0.33, alpha: 1) : .white
        
        UIView.animate(withDuration: 0.2) {
            self.likeButton.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
        } completion: { _ in
            UIView.animate(withDuration: 0.2) {
                self.likeButton.transform = .identity
            }
        }
    }

    @objc private func nextTapped() {
        let nextIndex = isShuffleOn && playlist.count > 1 ?
            Int.random(in: 0..<playlist.count) :
            (currentTrackIndex + 1) % playlist.count
        loadTrack(at: nextIndex)
        player?.play()
        startTimer()
        updatePlayPauseButton(isPlaying: true)
    }
    
    @objc private func previousTapped() {
        if let p = player, p.currentTime > 3 {
            p.currentTime = 0
        } else {
            let prev = (currentTrackIndex - 1 + playlist.count) % playlist.count
            loadTrack(at: prev)
            player?.play()
            startTimer()
            updatePlayPauseButton(isPlaying: true)
        }
    }
    
    @objc private func shuffleTapped() {
        isShuffleOn.toggle()
        shuffleButton.tintColor = isShuffleOn ? UIColor(red: 0.12, green: 0.73, blue: 0.33, alpha: 1) : UIColor.white.withAlphaComponent(0.7)
    }
    
    @objc private func repeatTapped() {
        switch repeatMode {
        case .off: repeatMode = .all
        case .all: repeatMode = .one
        case .one: repeatMode = .off
        }
        let icon = repeatMode == .one ? "repeat.1" : "repeat"
        repeatButton.setImage(UIImage(systemName: icon, withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)), for: .normal)
        repeatButton.tintColor = repeatMode == .off ? UIColor.white.withAlphaComponent(0.7) : UIColor(red: 0.12, green: 0.73, blue: 0.33, alpha: 1)
    }
    
    @objc private func sliderValueChanged() {
        guard let p = player else { return }
        currentTimeLabel.text = formatTime(Double(progressSlider.value) * p.duration)
        remainingTimeLabel.text = formatTime(p.duration - Double(progressSlider.value) * p.duration)
    }
    
    @objc private func sliderTouchEnded() {
        guard let p = player else { return }
        p.currentTime = Double(progressSlider.value) * p.duration
    }
    
    private func startTimer() {
        playbackTimer?.invalidate()
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateProgress()
        }
    }
    
    private func updateProgress() {
        guard let p = player, p.duration > 0 else { return }
        progressSlider.value = Float(p.currentTime / p.duration)
        currentTimeLabel.text = formatTime(p.currentTime)
        remainingTimeLabel.text = formatTime(p.duration - p.currentTime)
    }
    
    private func updatePlayPauseButton(isPlaying: Bool) {
        let config = UIImage.SymbolConfiguration(pointSize: 50, weight: .bold)
        let name = isPlaying ? "pause.circle.fill" : "play.circle.fill"
        playPauseButton.setImage(UIImage(systemName: name, withConfiguration: config), for: .normal)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let m = Int(time) / 60
        let s = Int(time) % 60
        return String(format: "%d:%02d", m, s)
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if repeatMode == .one {
            player.currentTime = 0
            player.play()
        } else if repeatMode == .all || currentTrackIndex < playlist.count - 1 {
            nextTapped()
        } else {
            updatePlayPauseButton(isPlaying: false)
            playbackTimer?.invalidate()
        }
    }
    
    private func setupAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }
    
    private func setupRemoteControls() {
        let cc = MPRemoteCommandCenter.shared()
        cc.playCommand.addTarget { [weak self] _ in
            self?.player?.play()
            self?.startTimer()
            self?.updatePlayPauseButton(isPlaying: true)
            return .success
        }
        cc.pauseCommand.addTarget { [weak self] _ in
            self?.player?.pause()
            self?.playbackTimer?.invalidate()
            self?.updatePlayPauseButton(isPlaying: false)
            return .success
        }
        cc.nextTrackCommand.addTarget { [weak self] _ in
            self?.nextTapped()
            return .success
        }
        cc.previousTrackCommand.addTarget { [weak self] _ in
            self?.previousTapped()
            return .success
        }
    }
    
    private func updateNowPlayingInfo() {
        guard let p = player else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: trackTitleLabel.text ?? "",
            MPMediaItemPropertyPlaybackDuration: p.duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: p.currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: p.isPlaying ? 1.0 : 0.0
        ]
        if let img = artworkImageView.image {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: img.size) { _ in img }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}

extension ViewController {
    static func bundleTrackURLs() -> [URL] {
        let exts = ["mp3", "m4a", "aac", "wav"]
        return exts.flatMap { Bundle.main.urls(forResourcesWithExtension: $0, subdirectory: "tracks") ?? [] }
    }
}

