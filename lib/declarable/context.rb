# frozen_string_literal: true

require_relative "action"

module Declarable
  class Context
    def initialize(definition, initial_values = {})
      @definition = definition
      @data = {}
      @memoized_derivations = {}

      @definition.states.each do |name, config|
        value = initial_values.fetch(name, config[:default])
        Validator.validate!(name, value, config[:validations]) if config[:validations]
        @data[name] = value
      end
    end

    def method_missing(method_name, *args, &block)
      if method_name.end_with?("=")
        state_name = method_name.to_s.chomp("=").to_sym
        return super unless @data.key?(state_name) # Разрешаем менять только базовые `state`

        set_state(state_name, args.first)
      else
        value = get_value(method_name)
        return value unless value.nil?

        if @definition.actions.key?(method_name)
          action_block = @definition.actions[method_name]
          return Action.new(self, action_block)
        end

        super
      end
    end

    def respond_to_missing?(method_name, include_private = false)
      name = method_name.to_s.chomp("=").to_sym
      @data.key?(name) || @definition.derivations.key?(name) || @definition.actions.key?(name) || super
    end

    private

    def get_value(name)
      return @data[name] if @data.key?(name)
      return @memoized_derivations[name] if @memoized_derivations.key?(name)

      if @definition.derivations.key?(name)
        return execute_derivation(name)
      end

      nil
    end

    def set_state(name, value)
      state_config = @definition.states[name]
      # Вызываем валидатор перед изменением значения
      Validator.validate!(name, value, state_config[:validations]) if state_config[:validations]

      return if @data[name] == value

      @data[name] = value
      invalidate_cache_for(name)
    end

    def invalidate_cache_for(state_name)
      dependents = @definition.dependency_graph[state_name]
      return unless dependents

      dependents.each do |dependent_name|
        if @memoized_derivations.delete(dependent_name)
          invalidate_cache_for(dependent_name)
        end
      end
    end

    def execute_derivation(name)
      derivation = @definition.derivations[name]

      dependency_values = derivation[:dependencies].map { |dep| get_value(dep) }

      @memoized_derivations[name] = derivation[:block].call(*dependency_values)
    end
  end
end
