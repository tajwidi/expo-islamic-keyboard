require 'json'

package = JSON.parse(File.read(File.join(__dir__, '..', 'package.json')))

Pod::Spec.new do |s|
  s.name           = 'ExpoIslamicKeyboard'
  s.version        = package['version']
  s.summary        = package['description']
  s.description    = package['description']
  s.license        = package['license']
  s.author         = package['author']
  s.homepage       = package['homepage']
  # The keyboard needs iOS 17 (see KeyboardController), but an app that also runs on older iPhones can have it. This is a new
  # Expo app's own minimum: with a higher one here, Expo would leave the package out of it, with no more than a warning.
  s.platforms      = { :ios => '16.4' }
  s.swift_version  = '5.9'
  s.source         = { git: 'https://github.com/tajwidi/expo-islamic-keyboard.git', tag: "v#{s.version}" }
  s.static_framework = true

  s.dependency 'ExpoModulesCore'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'SWIFT_COMPILATION_MODE' => 'wholemodule',
  }

  s.source_files = '**/*.swift'
  # The typeface goes into the app with its licence beside it.
  s.resource_bundles = { 'ExpoIslamicKeyboard' => ['Fonts/*'] }
end
