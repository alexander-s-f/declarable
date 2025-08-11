# frozen_string_literal: true

module Declarable
  class Definition
    attr_reader :states, :derivations, :dependency_graph, :actions

    def initialize
      @states = {}
      @derivations = {}
      # dependency_graph: { state_a: [:derivation_x, :derivation_y] }
      @dependency_graph = Hash.new { |h, k| h[k] = [] }
      @actions = {}
    end

    def state(name, default: nil, validates: {})
      @states[name.to_sym] = {
        default: default,
        validations: validates
      }
    end

    def derive(name, from:, &block)
      dependencies = Array(from)
      derivation_name = name.to_sym

      @derivations[derivation_name] = {
        dependencies: dependencies,
        block: block
      }

      dependencies.each do |dep|
        @dependency_graph[dep] << derivation_name
      end
    end

    def action(name, &block)
      @actions[name.to_sym] = block
    end
  end
end
