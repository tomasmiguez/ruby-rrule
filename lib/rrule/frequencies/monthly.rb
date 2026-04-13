# frozen_string_literal: true

module RRule
  class Monthly < Frequency
    def possible_days
      # yday is 1-indexed, need results 0-indexed
      (Date.new(current_date.year, current_date.month, 1).yday - 1..Date.new(current_date.year, current_date.month, -1).yday - 1).to_a
    end

    private

    def advance_by
      { months: context.options[:interval] }
    end
  end
end
