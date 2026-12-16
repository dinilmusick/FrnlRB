# frozen_string_literal: true

require "gutrb"
require "krnlrb"

module FrnlRB
  VERSION = "0.1.0"

  AccessibilityContract = Struct.new(:role, :label, :focusable, :live, keyword_init: true) do
    def initialize(role:, label:, focusable: true, live: "off")
      super
    end

    def valid?
      !GutRB::StringConcepts.blank?(role) && !GutRB::StringConcepts.blank?(label) && %w[off polite assertive].include?(live)
    end
  end

  ComponentDefinition = Struct.new(:name, :version, :props, :slots, :accessibility, keyword_init: true) do
    def initialize(name:, version: "0.1.0", props: {}, slots: [], accessibility: nil)
      super
    end
  end

  class ComponentRegistry
    def initialize
      @items = {}
    end

    def register(comp)
      @items[comp.name] = comp
    end

    def get(name)
      @items[name]
    end

    def has?(name)
      @items.key?(name)
    end

    def list_names
      @items.keys.sort
    end
  end

  class FrontendStore
    def initialize(initial = {})
      @state = initial.dup
      @subs = []
    end

    def get(key, default = nil)
      @state.fetch(key, default)
    end

    def set(key, value)
      @state[key] = value
      @subs.each { |fn| fn.call(@state.dup) }
    end

    def subscribe(&block)
      @subs << block
    end

    def snapshot
      @state.dup
    end
  end

  class Router
    def initialize
      @routes = {}
      @history = []
    end

    def register(path, target)
      @routes[GutRB::UrlConcepts.normalize_storage_path(path)] = target
    end

    def navigate(path)
      norm = GutRB::UrlConcepts.normalize_storage_path(path)
      return nil unless @routes.key?(norm)

      @history << norm
      @routes[norm]
    end

    def current
      @history.last
    end
  end

  class ThemeManager
    attr_reader :active_theme

    def initialize(default_theme = "light")
      @themes = {
        "light" => { "bg" => "#ffffff", "fg" => "#111111" },
        "dark" => { "bg" => "#111111", "fg" => "#ffffff" }
      }
      @active_theme = default_theme
    end

    def register(name, tokens)
      @themes[name] = tokens.dup
    end

    def set_theme(name)
      return false unless @themes.key?(name)

      @active_theme = name
      true
    end

    def token(key, default = nil)
      @themes.dig(@active_theme, key) || default
    end
  end

  module ValidationEngine
    module_function

    def validate_field(value, rules = {})
      errs = []
      s = value.nil? ? "" : value.to_s
      errs << "required" if rules[:required] && GutRB::StringConcepts.blank?(s)
      errs << "min_length" if rules[:min_length] && s.length < rules[:min_length].to_i
      errs << "email" if rules[:email] && !GutRB::StringConcepts.blank?(s) && !GutRB::StringConcepts.email?(s)
      errs
    end
  end

  class UiSession
    attr_reader :session_id, :locale, :mounted, :events

    def initialize(session_id = "default", locale = "en-US")
      @session_id = session_id
      @locale = locale
      @mounted = []
      @events = []
    end

    def mount(name)
      @mounted << name unless @mounted.include?(name)
      @events << "mount:#{name}"
    end

    def unmount(name)
      @mounted.delete(name)
      @events << "unmount:#{name}"
    end
  end

  class FrontendFacade
    attr_reader :runtime, :registry, :store, :router, :themes, :session

    def initialize(runtime = KrnlRB::ServiceRuntime.new)
      @runtime = runtime
      @registry = ComponentRegistry.new
      @store = FrontendStore.new
      @router = Router.new
      @themes = ThemeManager.new
      @session = UiSession.new
    end
  end
end
