# frozen_string_literal: true

require "gutrb"

module FrnlRB
  VERSION = "0.1.0"

  class StateStore
    def initialize(initial_state = {})
      @state = initial_state.dup
      @listeners = []
    end

    def snapshot
      @state.dup
    end

    def update(patch = {})
      @state.merge!(patch)
      @listeners.each { |listener| listener.call(snapshot) }
      snapshot
    end

    def subscribe(&listener)
      GutRB.invariant(block_given?, "Listener block is required")
      @listeners << listener
      listener
    end
  end
end
