# frozen_string_literal: true

module RRule
  class Frequency
    attr_reader :current_date, :filters, :generator, :timeset

    def initialize(context, filters, generator, timeset, start_date: nil)
      @context = context
      @current_date = start_date || context.dtstart
      @filters = filters
      @generator = generator
      @timeset = timeset
    end

    def advance
      old_date = current_date
      date = (Date.new(current_date.year, current_date.month, current_date.day) >> ((advance_by[:years] || 0) * 12 + (advance_by[:months] || 0))) + (advance_by[:days] || 0)

      if current_date.is_a?(Date) && !current_date.is_a?(Time)
        @current_date = date
      else
        tz = TZInfo::Timezone.get(context.tz)
        base_utc = tz.local_time(date.year, date.month, date.day, current_date.hour, current_date.min, current_date.sec).getutc
        @current_date = tz.to_local(base_utc + (advance_by[:hours] || 0) * 3600 + (advance_by[:minutes] || 0) * 60 + (advance_by[:seconds] || 0))
      end

      context.rebuild(@current_date.year, @current_date.month) unless same_month(old_date, @current_date)
    end

    def next_occurrences
      possible_days_of_year = possible_days

      if filters.any?
        possible_days_of_year.each_with_index do |day_index, i|
          possible_days_of_year[i] = nil if filters.any? { |filter| filter.reject?(day_index) }
        end
      end

      generator.combine_dates_and_times(possible_days_of_year, timeset).tap do
        advance
      end
    end

    def self.for_options(options)
      case options[:freq]
      when 'SECONDLY'
        Secondly
      when 'MINUTELY'
        Minutely
      when 'HOURLY'
        Hourly
      when 'DAILY'
        Daily
      when 'WEEKLY'
        if options[:simple_weekly] && !options[:bymonth]
          SimpleWeekly # simplified and faster version if we don't need to deal with filtering
        else
          Weekly
        end
      when 'MONTHLY'
        Monthly
      when 'YEARLY'
        Yearly
      else
        raise InvalidRRule, 'Valid FREQ value is required'
      end
    end

    private

    attr_reader :context

    def same_month(first_date, second_date)
      first_date.month == second_date.month && first_date.year == second_date.year
    end
  end
end
