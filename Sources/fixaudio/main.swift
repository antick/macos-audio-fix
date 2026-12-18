// Un-sticks monitor (DisplayPort/HDMI) audio outputs by switching each one's
// format to another value and back, which makes macOS rebuild the audio stream.
import CoreAudio
import Foundation

func addr(_ sel: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
  AudioObjectPropertyAddress(mSelector: sel, mScope: scope, mElement: kAudioObjectPropertyElementMain)
}
func u32s(_ id: AudioObjectID, _ sel: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> [UInt32] {
  var a = addr(sel, scope); var s: UInt32 = 0
  AudioObjectGetPropertyDataSize(id, &a, 0, nil, &s)
  var out = [UInt32](repeating: 0, count: Int(s) / 4)
  AudioObjectGetPropertyData(id, &a, 0, nil, &s, &out)
  return out
}
func name(_ id: AudioObjectID) -> String {
  var a = addr(kAudioObjectPropertyName); var n: Unmanaged<CFString>?
  var s = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
  AudioObjectGetPropertyData(id, &a, 0, nil, &s, &n)
  return (n?.takeRetainedValue() as String?) ?? "?"
}
func physical(_ st: AudioStreamID) -> AudioStreamBasicDescription {
  var a = addr(kAudioStreamPropertyPhysicalFormat); var f = AudioStreamBasicDescription()
  var s = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
  AudioObjectGetPropertyData(st, &a, 0, nil, &s, &f)
  return f
}
func setPhysical(_ st: AudioStreamID, _ fmt: AudioStreamBasicDescription) -> OSStatus {
  var a = addr(kAudioStreamPropertyPhysicalFormat); var f = fmt
  return AudioObjectSetPropertyData(st, &a, 0, nil, UInt32(MemoryLayout<AudioStreamBasicDescription>.size), &f)
}
func available(_ st: AudioStreamID) -> [AudioStreamBasicDescription] {
  var a = addr(kAudioStreamPropertyAvailablePhysicalFormats); var s: UInt32 = 0
  AudioObjectGetPropertyDataSize(st, &a, 0, nil, &s)
  var out = [AudioStreamRangedDescription](repeating: AudioStreamRangedDescription(), count: Int(s) / MemoryLayout<AudioStreamRangedDescription>.size)
  AudioObjectGetPropertyData(st, &a, 0, nil, &s, &out)
  return out.map { $0.mFormat }
}
func same(_ x: AudioStreamBasicDescription, _ y: AudioStreamBasicDescription) -> Bool {
  x.mSampleRate == y.mSampleRate && x.mBitsPerChannel == y.mBitsPerChannel && x.mChannelsPerFrame == y.mChannelsPerFrame
}
func waitFor(_ st: AudioStreamID, _ f: AudioStreamBasicDescription) {
  for _ in 0..<30 { if same(physical(st), f) { return }; usleep(100_000) }
}

var fixed = 0
for dev in u32s(AudioObjectID(kAudioObjectSystemObject), kAudioHardwarePropertyDevices) {
  let transport = u32s(dev, kAudioDevicePropertyTransportType).first ?? 0
  guard transport == kAudioDeviceTransportTypeDisplayPort || transport == kAudioDeviceTransportTypeHDMI else { continue }
  guard let st = u32s(dev, kAudioDevicePropertyStreams, kAudioObjectPropertyScopeOutput).first else { continue }
  let original = physical(st)
  guard let other = available(st).first(where: { !same($0, original) && $0.mChannelsPerFrame == original.mChannelsPerFrame }) else {
    print("\(name(dev)): no alternative format, skipped"); continue
  }
  let r1 = setPhysical(st, other); waitFor(st, other); usleep(300_000)
  let r2 = setPhysical(st, original); waitFor(st, original)
  let ok = r1 == 0 && r2 == 0 && same(physical(st), original)
  print("\(name(dev)): \(ok ? "reset" : "FAILED (status \(r1)/\(r2))")")
  if ok { fixed += 1 }
}
print(fixed == 0 ? "No monitor audio outputs were reset." : "Done. Reload the video tab.")
