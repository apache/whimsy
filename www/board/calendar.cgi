#!/usr/bin/env ruby
$LOAD_PATH.unshift '/srv/whimsy/lib'
require 'whimsy/asf'
require 'wunderbar/bootstrap'
require 'active_support/time'
require 'date'

calendar = IO.read("#{ASF::SVN['board']}/calendar.txt")
pattern = /\s*\*\) (.*)/

zones = [
  TZInfo::Timezone.get('America/Los_Angeles'),
  TZInfo::Timezone.get('America/New_York'),
  TZInfo::Timezone.get('Europe/London'),
  TZInfo::Timezone.get('Europe/Brussels'),
  TZInfo::Timezone.get('Asia/Kuala_Lumpur'),
  TZInfo::Timezone.get('Australia/Sydney')
]


prev = {}

_html do
  _h2 'Proposed board meeting times'

  _p %{
    Future meeting times in various time zones.
  }

  _p.bg_danger %{
    This background color indicates a local time change from the previous
    month.
  }

  _table.table do
    _thead do
     _tr do
       _th
       _th 'UTC'
       _th 'Los Angeles'
       _th 'New York'
       _th 'London'
       _th 'Brussels'
       _th 'Kuala Lumpur'
       _th 'Sydney'
     end
    end

    _tbody calendar.scan(pattern).flatten do |date|
      datetime = DateTime.parse(date)
      next if datetime <= Date.today

      timeurl = 'https://www.timeanddate.com/worldclock/fixedtime.html?iso='

      _tr do
        _td datetime.strftime('%Y-%m-%d')
        _td do
          _a datetime.strftime('%H:%M'), href: "#{timeurl}#{datetime.iso8601}"
        end

        zones.each do |zone|
          if zone.to_s.include? 'Asia' or zone.to_s.include? 'Europe'
            local = datetime.in_time_zone(zone).strftime("%H:%M")
          else
            local = datetime.in_time_zone(zone).strftime("%-I:%M%P")
          end

          if prev[zone] != local and prev[zone]
            _td.bg_danger local
          else
            _td local
          end
          prev[zone] = local
        end
      end
    end
  end
end
