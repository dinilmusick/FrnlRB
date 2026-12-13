Gem::Specification.new do |spec|
  spec.name          = "ultrst-armada-frnlrb"
  spec.version       = "0.1.0"
  spec.authors       = ["dinilmusick"]
  spec.summary       = "ULTRST-Armada semantic frontend/UI state runtime for Ruby (Skipo ecosystem)"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.2"
  spec.files         = Dir["lib/**/*.rb"]
  spec.require_paths = ["lib"]
  spec.add_dependency "ultrst-armada-gutrb", ">= 0.1.0"
end
