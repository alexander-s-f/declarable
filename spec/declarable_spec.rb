# frozen_string_literal: true

require "spec_helper"

RSpec.describe Declarable do
  let(:test_class) do
    Class.new do
      include Declarable

      declarable do
        state :first_name, default: "John"
        state :last_name
        state :role, default: "user", validates: { inclusion: { in: %w[user admin] } }

        derive :full_name, from: [:first_name, :last_name] do |fname, lname|
          "#{fname} #{lname}"
        end

        action :promote do |context|
          context.role = "admin"
        end
      end

      def initialize(options = {})
        @context = initialize_declarable(options)
      end

      attr_reader :context
    end
  end

  describe "States" do
    it "sets default values" do
      instance = test_class.new(last_name: "Doe")
      expect(instance.context.first_name).to eq("John")
    end

    it "accepts initial values" do
      instance = test_class.new(first_name: "Jane", last_name: "Doe")
      expect(instance.context.first_name).to eq("Jane")
    end

    it "allows changing state values" do
      instance = test_class.new(last_name: "Doe")
      instance.context.first_name = "Jane"
      expect(instance.context.first_name).to eq("Jane")
    end
  end

  describe "Validations" do
    it "does not raise error for valid data" do
      expect { test_class.new(last_name: "Doe", role: "admin") }.not_to raise_error
    end

    it "raises ValidationError for invalid data" do
      expect { test_class.new(last_name: "Doe", role: "guest") }.to raise_error(Declarable::ValidationError, /is not in the list/)
    end
  end

  describe "Derivations" do
    let(:instance) { test_class.new(first_name: "John", last_name: "Doe") }

    it "computes a derived value" do
      expect(instance.context.full_name).to eq("John Doe")
    end

    it "memoizes the result of a derivation" do
      derivation_block = test_class.declarable_definition.derivations[:full_name][:block]

      expect(derivation_block).to receive(:call).with("John", "Doe").once.and_call_original

      instance.context.full_name
      instance.context.full_name
    end

    it "invalidates memoized result when a dependency changes" do
      derivation_block = test_class.declarable_definition.derivations[:full_name][:block]

      expect(derivation_block).to receive(:call).twice.and_call_original

      expect(instance.context.full_name).to eq("John Doe")

      instance.context.first_name = "Jane"

      expect(instance.context.full_name).to eq("Jane Doe")
    end
  end

  describe "Actions" do
    let(:instance) { test_class.new(last_name: "Doe") }

    it "returns an Action object" do
      expect(instance.context.promote).to be_a(Declarable::Action)
    end

    it "executes the action block when called" do
      expect(instance.context.role).to eq("user")

      instance.context.promote.call

      expect(instance.context.role).to eq("admin")
    end
  end
end
