# frozen_string_literal: true

require_relative "declarable/version"
require_relative "declarable/validation_error"
require_relative "declarable/validator"
require_relative "declarable/action"
require_relative "declarable/definition"
require_relative "declarable/context"

module Declarable
  def self.included(base)
    base.extend(ClassMethods)
    base.instance_variable_set(:@declarable_definition, nil)

    # Создаем методы для работы с class-level переменной
    base.define_singleton_method(:declarable_definition) do
      @declarable_definition
    end

    base.define_singleton_method(:declarable_definition=) do |value|
      @declarable_definition = value
    end
  end

  module ClassMethods
    # Наш главный DSL-метод
    def declarable(&block)
      self.declarable_definition = Definition.new
      self.declarable_definition.instance_eval(&block)
    end
  end

  private

  # Инициализатор, который будет вызываться в компоненте
  def initialize_declarable(options = {})
    # Создаем runtime-контекст, передавая ему описание и начальные значения
    @context = Context.new(self.class.declarable_definition, options)
  end
end