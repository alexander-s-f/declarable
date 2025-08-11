# frozen_string_literal: true

module Declarable
  class Action
    def initialize(context, block)
      @context = context
      @block = block
    end

    def call(*args)
      @context.instance_exec(@context, *args, &@block)
    end
  end
end
