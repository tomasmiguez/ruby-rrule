# frozen_string_literal: true

module RRule
  class SimpleWeekly < Frequency
    def next_occurrences
      correct_current_date_if_needed
      this_occurrence = current_date
      date = Date.new(@current_date.year, @current_date.month, @current_date.day) + context.options[:interval] * 7

      @current_date = if @current_date.is_a?(Date) && !@current_date.is_a?(Time)
        date
      else
        TZInfo::Timezone.get(context.tz).local_time(date.year, date.month, date.day, @current_date.hour, @current_date.min, @current_date.sec)
      end

      generator.process_timeset(this_occurrence, timeset)
    end

    def correct_current_date_if_needed
      target_wday = if context.options[:byweekday]&.any?
        context.options[:byweekday].first.index
      else
        context.dtstart.wday
      end

      while @current_date.wday != target_wday
        date = Date.new(@current_date.year, @current_date.month, @current_date.day) + 1
        @current_date = if @current_date.is_a?(Date) && !@current_date.is_a?(Time)
          date
        else
          TZInfo::Timezone.get(context.tz).local_time(date.year, date.month, date.day, @current_date.hour, @current_date.min, @current_date.sec)
        end
      end
    end
  end
end
