# frozen_string_literal: true

# lib/declarable/validator.rb
require_relative "validation_error"

module Declarable
  module Validator
    # Главный метод, который принимает имя, значение и хэш правил.
    def self.validate!(state_name, value, rules)
      rules.each do |rule_name, options|
        validator_method = "validate_#{rule_name}!"
        unless respond_to?(validator_method, true)
          raise "Unknown validator: #{rule_name}"
        end

        # Вызываем конкретный метод валидации
        public_send(validator_method, state_name, value, options)
      end
    end

    private

    # --- Наши конкретные валидаторы ---

    # Проверяет наличие значения
    def self.validate_presence!(state_name, value, options)
      is_blank = value.nil? || (value.respond_to?(:empty?) && value.empty?)
      if is_blank
        message = options.is_a?(Hash) ? options[:message] : "can't be blank"
        raise ValidationError, "`#{state_name}` #{message}"
      end
    end

    # Проверяет вхождение в коллекцию
    def self.validate_inclusion!(state_name, value, options)
      collection = options[:in]
      unless collection.include?(value)
        message = options.fetch(:message, "is not in the list: #{collection.join(', ')}")
        raise ValidationError, "`#{state_name}`: value `#{value}` #{message}"
      end
    end
  end
end
