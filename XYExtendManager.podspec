Pod::Spec.new do |s|
  s.name         = "XYExtendManager"
  s.version      = "5.5.9"
  s.summary      = "Extend Manager Library for iOS"
  s.description  = <<-DESC
                   A library for extending iOS application functionality with various utilities and categories.
                   DESC
  s.homepage     = "https://github.com/xuwenxindeai/XYExtendManager"
  s.license      = "MIT"
  s.author       = { "xuwenxin" => "xuwenxin@example.com" }
  s.platform     = :ios, "9.0"
  s.source       = { :git => "https://github.com/xuwenxindeai/XYExtendManager.git", :tag => "#{s.version}" }
  s.source_files = "*.{h,m}"
  s.requires_arc = true
end
