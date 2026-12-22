class Other
  def self.classify(ids)
    return {} if ids.empty?

    tlps = (ASF::Committee.load_committee_metadata || {})[:tlps] || {}
    attics = tlps.filter {|_k, v| v[:retired]}
    merged = tlps.filter {|_k, v| v[:merged_into]}

    ids.each_with_object({}) do |id, others|
      if merged.include? id # must be done before attic
        type = "Merged into #{merged[id][:merged_into]}"
        date = merged[id][:retired].to_s
      elsif attics.include? id
        type = 'Attic'
        date = attics[id][:retired].to_s
      else
        podling = ASF::Podling.find(id)
        if podling
          case podling.status
          when 'retired'
            type = 'Retired Podling'
            date = podling.enddate.to_s
          when 'graduated'
            type = "Podling graduated as #{podling.resolutionURL}"
            date = podling.enddate.to_s
          when 'current'
            type = "Renamed Podling => #{podling.name}"
            date = ''
          else
            type = 'Unknown Podling status - should not happen!'
            date = podling.status.to_s
          end
        else # not podling or Attic
          type = 'Unknown'
          date = ''
        end
      end
      others[id] = { type: type, date: date }
    end
  end
end
