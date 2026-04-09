# frozen_string_literal: true

module RRule
  class Generator
    attr_reader :context

    def initialize(context)
      @context = context
    end

    def process_timeset(date, timeset)
      return [date] if timeset.nil? || timeset.empty?

      tz = TZInfo::Timezone.get(context.tz)

      timeset.map do |time|
        hour_sets = (
          Array(time[:hour]).sort.map do |hour|
            Array(time[:minute]).sort.map do |minute|
              Array(time[:second]).sort.map { |second| [hour, minute, second] }
            end
          end
        ).flatten(2)

        hour_sets.map do |hour, minute, second|
          tz.local_time(
            date.year,
            date.month,
            date.day,
            hour,
            minute,
            second
          )
        end
      end.flatten
    end
  end
end
