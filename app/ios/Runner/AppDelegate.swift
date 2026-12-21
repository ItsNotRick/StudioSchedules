import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "VideoEditorPlugin") {
      VideoEditorPlugin.register(with: registrar)
    }
  }
}

final class VideoEditorPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private static let methodChannelName = "com.studioschedules.nyc_dance_calendar/video_editor"
  private static let progressChannelName = "com.studioschedules.nyc_dance_calendar/video_editor_progress"

  private var progressSink: FlutterEventSink?
  private var activeExportSession: AVAssetExportSession?
  private var progressTimer: Timer?
  private var exportCancelled = false
  private let exportLock = NSLock()

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = VideoEditorPlugin()
    let methodChannel = FlutterMethodChannel(
      name: methodChannelName,
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(instance, channel: methodChannel)

    let eventChannel = FlutterEventChannel(
      name: progressChannelName,
      binaryMessenger: registrar.messenger()
    )
    eventChannel.setStreamHandler(instance)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    progressSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    progressSink = nil
    return nil
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getMetadata":
      handleGetMetadata(call, result: result)
    case "extractThumbnails":
      handleExtractThumbnails(call, result: result)
    case "extractSingleThumbnail":
      handleExtractSingleThumbnail(call, result: result)
    case "exportSegments":
      handleExportSegments(call, result: result)
    case "cancelExport":
      handleCancelExport(result: result)
    case "setExcludedFromBackup":
      handleSetExcludedFromBackup(call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handleGetMetadata(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let args = call.arguments as? [String: Any],
      let sourcePath = args["sourcePath"] as? String
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing sourcePath", details: nil))
      return
    }

    DispatchQueue.global(qos: .userInitiated).async {
      let asset = AVURLAsset(url: URL(fileURLWithPath: sourcePath))
      let durationSeconds = CMTimeGetSeconds(asset.duration)
      let durationMs = durationSeconds.isFinite && durationSeconds > 0
        ? Int((durationSeconds * 1000.0).rounded())
        : 0

      var width = 0
      var height = 0
      if let track = asset.tracks(withMediaType: .video).first {
        let transformed = track.naturalSize.applying(track.preferredTransform)
        width = Int(abs(transformed.width).rounded())
        height = Int(abs(transformed.height).rounded())
      }

      DispatchQueue.main.async {
        result([
          "durationMs": durationMs,
          "width": width,
          "height": height,
        ])
      }
    }
  }

  private func handleExtractThumbnails(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let args = call.arguments as? [String: Any],
      let sourcePath = args["sourcePath"] as? String,
      let timestamps = args["timestampsMs"] as? [NSNumber]
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing sourcePath or timestampsMs", details: nil))
      return
    }
    let maxWidth = (args["maxWidth"] as? NSNumber)?.doubleValue ?? 160.0

    DispatchQueue.global(qos: .userInitiated).async {
      let asset = AVURLAsset(url: URL(fileURLWithPath: sourcePath))
      let generator = AVAssetImageGenerator(asset: asset)
      generator.appliesPreferredTrackTransform = true
      generator.maximumSize = CGSize(width: maxWidth, height: maxWidth)
      let tolerance = CMTime(seconds: 0.25, preferredTimescale: 600)
      generator.requestedTimeToleranceBefore = tolerance
      generator.requestedTimeToleranceAfter = tolerance

      var encoded: [Any] = []
      encoded.reserveCapacity(timestamps.count)
      for ts in timestamps {
        let time = CMTime(value: ts.int64Value, timescale: 1000)
        if let cgImage = try? generator.copyCGImage(at: time, actualTime: nil),
           let data = UIImage(cgImage: cgImage).jpegData(compressionQuality: 0.75) {
          encoded.append(FlutterStandardTypedData(bytes: data))
        } else {
          encoded.append(NSNull())
        }
      }

      DispatchQueue.main.async {
        result(encoded)
      }
    }
  }

  private func handleExtractSingleThumbnail(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let args = call.arguments as? [String: Any],
      let sourcePath = args["sourcePath"] as? String
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing sourcePath", details: nil))
      return
    }
    let timestampMs = (args["timestampMs"] as? NSNumber)?.int64Value ?? 0
    let maxWidth = (args["maxWidth"] as? NSNumber)?.doubleValue ?? 480.0

    DispatchQueue.global(qos: .userInitiated).async {
      let asset = AVURLAsset(url: URL(fileURLWithPath: sourcePath))
      let generator = AVAssetImageGenerator(asset: asset)
      generator.appliesPreferredTrackTransform = true
      generator.maximumSize = CGSize(width: maxWidth, height: maxWidth)
      let tolerance = CMTime(seconds: 0.25, preferredTimescale: 600)
      generator.requestedTimeToleranceBefore = tolerance
      generator.requestedTimeToleranceAfter = tolerance

      let time = CMTime(value: timestampMs, timescale: 1000)
      let data: FlutterStandardTypedData?
      if let cgImage = try? generator.copyCGImage(at: time, actualTime: nil),
         let jpeg = UIImage(cgImage: cgImage).jpegData(compressionQuality: 0.78) {
        data = FlutterStandardTypedData(bytes: jpeg)
      } else {
        data = nil
      }

      DispatchQueue.main.async {
        result(data)
      }
    }
  }

  private func handleExportSegments(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let args = call.arguments as? [String: Any],
      let sourcePath = args["sourcePath"] as? String,
      let outputPath = args["outputPath"] as? String,
      let rawSegments = args["segments"] as? [[String: Any]]
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing export arguments", details: nil))
      return
    }
    let maxShortSide = (args["maxShortSide"] as? NSNumber)?.doubleValue ?? 1080.0

    DispatchQueue.global(qos: .userInitiated).async { [weak self] in
      guard let self = self else { return }

      let sourceURL = URL(fileURLWithPath: sourcePath)
      let outputURL = URL(fileURLWithPath: outputPath)
      try? FileManager.default.removeItem(at: outputURL)

      let asset = AVURLAsset(url: sourceURL)
      guard let srcVideoTrack = asset.tracks(withMediaType: .video).first else {
        DispatchQueue.main.async {
          result(FlutterError(code: "NO_VIDEO_TRACK", message: "Source file has no video track", details: nil))
        }
        return
      }

      let composition = AVMutableComposition()
      guard let compVideoTrack = composition.addMutableTrack(
        withMediaType: .video,
        preferredTrackID: kCMPersistentTrackID_Invalid
      ) else {
        DispatchQueue.main.async {
          result(FlutterError(code: "COMPOSITION_FAILED", message: "Could not create video track", details: nil))
        }
        return
      }
      compVideoTrack.preferredTransform = srcVideoTrack.preferredTransform

      let srcAudioTrack = asset.tracks(withMediaType: .audio).first
      let compAudioTrack: AVMutableCompositionTrack? = srcAudioTrack != nil
        ? composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
        : nil

      let assetDuration = asset.duration
      var cursor = CMTime.zero
      var insertedCount = 0

      do {
        for seg in rawSegments {
          let startMs = (seg["startMs"] as? NSNumber)?.int64Value ?? 0
          let endMs = (seg["endMs"] as? NSNumber)?.int64Value ?? 0
          let speed = min(max((seg["speed"] as? NSNumber)?.doubleValue ?? 1.0, 0.25), 2.0)
          let start = CMTimeMaximum(.zero, CMTime(value: startMs, timescale: 1000))
          let end = CMTimeMinimum(assetDuration, CMTime(value: endMs, timescale: 1000))
          let rangeDuration = CMTimeSubtract(end, start)
          if CMTimeCompare(rangeDuration, .zero) <= 0 {
            continue
          }
          let timeRange = CMTimeRange(start: start, duration: rangeDuration)
          try compVideoTrack.insertTimeRange(timeRange, of: srcVideoTrack, at: cursor)

          var audioInsertedDuration: CMTime?
          if let audioSrc = srcAudioTrack, let audioDst = compAudioTrack {
            let audioRange = CMTimeRange(
              start: start,
              duration: CMTimeMinimum(rangeDuration, CMTimeSubtract(audioSrc.timeRange.end, start))
            )
            if CMTimeCompare(audioRange.duration, .zero) > 0 {
              try? audioDst.insertTimeRange(audioRange, of: audioSrc, at: cursor)
              audioInsertedDuration = audioRange.duration
            }
          }

          if abs(speed - 1.0) > 0.001 {
            let scaledVideoDuration = CMTimeMultiplyByFloat64(rangeDuration, multiplier: 1.0 / speed)
            compVideoTrack.scaleTimeRange(
              CMTimeRange(start: cursor, duration: rangeDuration),
              toDuration: scaledVideoDuration
            )
            if let audioDst = compAudioTrack, let audioDuration = audioInsertedDuration {
              let scaledAudioDuration = CMTimeMultiplyByFloat64(audioDuration, multiplier: 1.0 / speed)
              audioDst.scaleTimeRange(
                CMTimeRange(start: cursor, duration: audioDuration),
                toDuration: scaledAudioDuration
              )
            }
            cursor = CMTimeAdd(cursor, scaledVideoDuration)
          } else {
            cursor = CMTimeAdd(cursor, rangeDuration)
          }
          insertedCount += 1
        }
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: "INSERT_FAILED", message: error.localizedDescription, details: nil))
        }
        return
      }

      if insertedCount == 0 {
        DispatchQueue.main.async {
          result(FlutterError(code: "EMPTY_SEGMENTS", message: "No valid clip segments to export", details: nil))
        }
        return
      }

      let transformed = srcVideoTrack.naturalSize.applying(srcVideoTrack.preferredTransform)
      let shortSide = min(abs(transformed.width), abs(transformed.height))
      let preset = shortSide > maxShortSide
        ? AVAssetExportPreset1920x1080
        : AVAssetExportPresetHighestQuality

      guard let exportSession = AVAssetExportSession(asset: composition, presetName: preset) else {
        DispatchQueue.main.async {
          result(FlutterError(code: "EXPORT_INIT_FAILED", message: "Could not initialize AVAssetExportSession", details: nil))
        }
        return
      }

      exportSession.outputURL = outputURL
      exportSession.outputFileType = .mp4
      exportSession.shouldOptimizeForNetworkUse = true
      exportSession.audioTimePitchAlgorithm = .timeDomain

      self.exportLock.lock()
      self.exportCancelled = false
      self.activeExportSession = exportSession
      self.exportLock.unlock()

      DispatchQueue.main.async {
        self.progressTimer?.invalidate()
        self.progressTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self, weak exportSession] _ in
          guard let self = self, let session = exportSession else { return }
          self.progressSink?(Double(session.progress))
        }
      }

      exportSession.exportAsynchronously { [weak self] in
        guard let self = self else { return }
        DispatchQueue.main.async {
          self.progressTimer?.invalidate()
          self.progressTimer = nil

          self.exportLock.lock()
          let wasCancelled = self.exportCancelled
          if self.activeExportSession === exportSession {
            self.activeExportSession = nil
          }
          self.exportLock.unlock()

          if wasCancelled || exportSession.status == .cancelled {
            try? FileManager.default.removeItem(at: outputURL)
            result(FlutterError(code: "CANCELLED", message: "Export cancelled", details: nil))
            return
          }

          guard exportSession.status == .completed else {
            try? FileManager.default.removeItem(at: outputURL)
            let msg = exportSession.error?.localizedDescription ?? "Unknown export failure"
            result(FlutterError(code: "EXPORT_FAILED", message: msg, details: nil))
            return
          }

          self.progressSink?(1.0)
          let outSeconds = CMTimeGetSeconds(composition.duration)
          let durationMs = outSeconds.isFinite && outSeconds > 0
            ? Int((outSeconds * 1000.0).rounded())
            : 0
          let attrs = try? FileManager.default.attributesOfItem(atPath: outputPath)
          let fileSizeBytes = (attrs?[.size] as? NSNumber)?.int64Value ?? 0

          result([
            "durationMs": durationMs,
            "fileSizeBytes": fileSizeBytes,
          ])
        }
      }
    }
  }

  private func handleCancelExport(result: @escaping FlutterResult) {
    exportLock.lock()
    exportCancelled = true
    let session = activeExportSession
    exportLock.unlock()
    session?.cancelExport()
    result(nil)
  }

  private func handleSetExcludedFromBackup(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let args = call.arguments as? [String: Any],
      let dirPath = args["directoryPath"] as? String
    else {
      result(nil)
      return
    }
    var url = URL(fileURLWithPath: dirPath)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try? url.setResourceValues(values)
    result(nil)
  }
}
