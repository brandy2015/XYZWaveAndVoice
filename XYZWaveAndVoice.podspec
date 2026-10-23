 

Pod::Spec.new do |s|
  s.name             = 'XYZWaveAndVoice'
  s.version          = '0.1.4'
  s.summary          = 'An iOS waveform view with a speech-to-text integration example.'
  s.description      = <<-DESC
                        XYZWaveAndVoice provides a reusable UIKit waveform view.
                        The repository includes a speech-to-text example using Apple's Speech framework.
                        Speaker identification and voice biometric authentication are not implemented.
                       DESC
  s.homepage         = 'https://github.com/brandy2015/XYZWaveAndVoice'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = 'XYZTech'
  s.source           = { :git => 'https://github.com/brandy2015/XYZWaveAndVoice.git', :tag => s.version.to_s }
  s.source_files     = 'XYZWaveAndVoice/Sources/**/*'
  s.requires_arc     = true
  s.frameworks       = 'Foundation', 'AVFoundation', 'Speech'
  
  # Specify Swift version
  s.swift_versions   = ['5.0']

  # Set the iOS deployment target to 15.0
  s.ios.deployment_target = '15.0'
end
