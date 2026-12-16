# frozen_string_literal: true

require "minitest/autorun"
require "frnlrb"

class FrnlRBTest < Minitest::Test
  def test_frnlrb_parity
    facade = FrnlRB::FrontendFacade.new
    a11y = FrnlRB::AccessibilityContract.new(role: "button", label: "Save")
    assert a11y.valid?

    facade.registry.register(FrnlRB::ComponentDefinition.new(name: "SaveBtn", accessibility: a11y))
    assert facade.registry.has?("SaveBtn")
    assert_equal ["SaveBtn"], facade.registry.list_names

    facade.router.register("/home/", "HomeView")
    assert_equal "HomeView", facade.router.navigate("/home")
    assert_equal "/home", facade.router.current

    assert facade.themes.set_theme("dark")
    assert_equal "#111111", facade.themes.token("bg")

    seen = []
    facade.store.subscribe { |s| seen << s["count"] }
    facade.store.set("count", 1)
    assert_equal [1], seen

    facade.session.mount("SaveBtn")
    assert_includes facade.session.mounted, "SaveBtn"
    assert_equal ["email"], FrnlRB::ValidationEngine.validate_field("bad", required: true, email: true)
    assert_equal [], FrnlRB::ValidationEngine.validate_field("a@b.com", required: true, email: true)
  end
end
