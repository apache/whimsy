#!/usr/bin/env ruby
# Defines partial standards for Apache website checker
# TODO better document individual scans with specific policies
module SiteStandards
  extend self
  CHECK_TEXT      = 'text'      # (optional) Regex of <a ...>Text to scan for</a>, of a.text.downcase.strip
  CHECK_CAPTURE   = 'capture'   # a_href minimal regex to capture - for license, we capture the link if it points to apache.org somewhere
  CHECK_VALIDATE  = 'validate'  # a_href detailed regex to expect for compliance; it must point to one of our actual licenses to pass
  CHECK_TYPE      = 'type'      # 'href', 'text' or 'message'
  CHECK_POLICY    = 'policy'    # URL to policy statement for this check
  CHECK_DOC       = 'doc'       # Explanation of what the check is looking for

  # Checks done only for TLPs (i.e. not podlings)
  TLP_CHECKS = {
    'uri' => { # Custom: merely saves uri of site
      CHECK_TEXT => nil,
      CHECK_CAPTURE => nil,
      CHECK_VALIDATE => %r{https?://[^.]+\.apache\.org},
      CHECK_TYPE => 'href',
      CHECK_POLICY => 'https://www.apache.org/foundation/marks/pmcs#websites',
      CHECK_DOC => 'The homepage for any ProjectName must be served from http://ProjectName.apache.org',
      },
  }
  # Checks done only for Incubator podlings
  PODLING_CHECKS = {
    'uri' => {
      CHECK_TEXT => nil,
      CHECK_CAPTURE => %r{https?://[^.]+\.apache\.org},
      CHECK_VALIDATE => %r{https?://[^.]+\.apache\.org},
      CHECK_TYPE => 'href',
      CHECK_POLICY => 'https://incubator.apache.org/guides/sites.html#podling_website_requirements',
      CHECK_DOC => 'The homepage for any podling must be served from http://podlingname.apache.org',
      },
    'disclaimer' => { # textnode_check: txt =~ / Incubation is required of all newly accepted projects /
      CHECK_TEXT => %r{Incubation is required of all newly accepted projects},
      CHECK_CAPTURE => %r{Incubation is required of all newly accepted projects},
      CHECK_VALIDATE =>  %r{Apache \S+( \S+)?( \([Ii]ncubating\))? is an effort undergoing [Ii]ncubation at [Tt]he Apache Software Foundation \(ASF\),? sponsored by the (Apache )?\S+( PMC)?. Incubation is required of all newly accepted projects until a further review indicates that the infrastructure, communications, and decision making process have stabilized in a manner consistent with other successful ASF projects. While incubation status is not necessarily a reflection of the completeness or stability of the code, it does indicate that the project has yet to be fully endorsed by the ASF.},
      CHECK_TYPE => 'text',
      CHECK_POLICY => 'https://incubator.apache.org/guides/branding.html#disclaimers',
      CHECK_DOC => 'All Apache Incubator Podling sites must contain the incubating disclaimer.',
      },
  }
  # Checks done for all podlings|projects
  COMMON_CHECKS = {
    'foundation' => { # Custom: a_href =~ ... then custom checking for hover/title text
      CHECK_TEXT => %r{apache|asf|foundation}i,
      CHECK_CAPTURE => %r{^(https?:)?//(www\.)?apache\.org/?$},
      CHECK_VALIDATE => %r{apache|asf|foundation}i,
      CHECK_TYPE => 'text',
      CHECK_POLICY => 'https://www.apache.org/foundation/marks/pmcs#navigation',
      CHECK_DOC => 'All projects must feature some prominent link back to the main ASF homepage at http://www.apache.org/',
    },
    # <script src="https://www.apachecon.com/event-images/snippet.js">
    # https://events.apache.org/
    # https://[www.]apache.org/events/current-event[.html] => https://events.apache.org/
    'events' => { # Custom: a_href.include? 'apache.org/events/' then custom check for img
      CHECK_TEXT => nil,
      CHECK_CAPTURE => %r{apachecon\.com/event-images|events\.apache\.org|apache\.org/events/current-event},
      CHECK_VALIDATE => %r{^https?://((www\.)?apache\.org/events/current-event|events\.apache\.org|www\.apachecon\.com/event-images/snippet\.js)},
      CHECK_TYPE => 'href',
      CHECK_POLICY => 'https://www.apachecon.com/event-images/',
      CHECK_DOC => 'Projects SHOULD include a link to any current CommunityOverCode event, or to the events.apache.org site, as provided by VP, Conferences.',
    },
    'license' => { # link_check a_text =~ /^license$/ and a_href.include? 'apache.org'
      CHECK_TEXT => /^license$/,
      CHECK_CAPTURE => %r{apache\.org},
      CHECK_VALIDATE => %r{^https?://.*apache.org/licenses/?$},
      CHECK_TYPE => 'href',
      CHECK_POLICY => 'https://www.apache.org/foundation/marks/pmcs#navigation',
      CHECK_DOC => 'There should be a "License" (*not* "Licenses") navigation link which points to: http[s]://www.apache.org/licenses[/]. (Do not link to sub-pages)',
    },
    'thanks' => { # link_check a_text =~ /\A(sponsors|thanks!?|thanks to our sponsors)\z/
        CHECK_TEXT => /\A(sponsors|thanks!?|thanks to our sponsors)\z/,
        CHECK_CAPTURE => /\A(sponsors|thanks!?|thanks to our sponsors)\z/,
        CHECK_VALIDATE => %r{^https?://.*apache.org/foundation/(thanks|sponsors)},
        CHECK_TYPE => 'href',
        CHECK_POLICY => 'https://www.apache.org/foundation/marks/pmcs#navigation',
        CHECK_DOC => '"Sponsors", "Thanks" or "Thanks to our Sponsors" should link to: http://www.apache.org/foundation/thanks.html or sponsors.html',
    },
    'security' => { # link_check a_text == 'security'
      CHECK_TEXT => /security/,
      CHECK_CAPTURE => /security/,
      CHECK_VALIDATE => %r{^(https?://.*apache.org|[^:]*)/.*[Ss]ecurity},
      CHECK_TYPE => 'href',
      CHECK_POLICY => 'https://www.apache.org/foundation/marks/pmcs#navigation',
      CHECK_DOC => '"Security" should link to either to a project-specific page [...], or to the main http://www.apache.org/security/ page.',
    },
    'sponsorship' => { # link_check ['sponsorship', 'donate', 'sponsor apache','sponsoring apache'].include? a_text
      CHECK_TEXT => %r{sponsorship|\bdonate\b|sponsor\sapache|sponsoring\sapache|\bsponsor\b},
      CHECK_CAPTURE => %r{sponsorship|\bdonate\b|sponsor\sapache|sponsoring\sapache|\bsponsor\b},
      CHECK_VALIDATE => %r{^https?://.*apache.org/foundation/sponsorship},
      CHECK_TYPE => 'href',
      CHECK_POLICY => 'https://www.apache.org/foundation/marks/pmcs#navigation',
      CHECK_DOC => '"Sponsorship", "Sponsor Apache", or "Donate" should link to: http://www.apache.org/foundation/sponsorship.html',
    },

    'trademarks' => {
      CHECK_TEXT => %r{\btrademarks\b},
      CHECK_CAPTURE => %r{\btrademarks\b},
      CHECK_VALIDATE => %r{trademarks of [Tt]he Apache Software Foundation},
      CHECK_TYPE => 'text',
      CHECK_POLICY => 'https://www.apache.org/foundation/marks/pmcs#attributions',
      CHECK_DOC => 'All project or product homepages must feature a prominent trademark attribution of all applicable Apache trademarks.',
    },
    'copyright' => { # textnode_check: txt =~ /Copyright / or txt =~ /©/
      CHECK_TEXT => %r{((Copyright|©).*apache|apache.*(Copyright|©))}i,
      CHECK_CAPTURE => %r{(Copyright|©)}i,
      CHECK_VALIDATE => %r{((Copyright|©).*apache|apache.*(Copyright|©))}i,
      CHECK_TYPE => 'text',
      CHECK_POLICY => 'https://www.apache.org/legal/src-headers.html#headers',
      CHECK_DOC => 'All website content SHOULD include a copyright notice for the ASF.',
    },

    'privacy' => { # link_check; allow original link (now redirected)
      CHECK_TEXT => %r{Privacy Policy}i,
      CHECK_CAPTURE => %r{(Privacy)}i,
      CHECK_VALIDATE => %r{\Ahttps://privacy\.apache\.org/policies/privacy-policy-public\.html\z
                          |
                          \Ahttps?://(?:www\.)?apache\.org/foundation/policies/privacy\.html\z
                          }ix,
      CHECK_TYPE => 'href',
      CHECK_POLICY => 'https://www.apache.org/foundation/marks/pmcs.html#navigation',
      CHECK_DOC => 'All websites must link to the Privacy Policy.',
    },

    'resources' => { # Custom: resources not outside ASF
      CHECK_TEXT => %r{Found \d+ external resources},
      CHECK_CAPTURE => %r{Found \d+ external resources},
      CHECK_VALIDATE => %r{Found 0 external resources},
      CHECK_TYPE => 'text',
      CHECK_POLICY => 'https://privacy.apache.org/faq/committers.html',
      CHECK_DOC => 'Websites must not link to externally hosted resources',
    },

    'image' => { # Custom: merely looks in IMAGE_DIR for #{id}.*
      CHECK_TEXT => nil,
      CHECK_CAPTURE => nil,
      CHECK_VALIDATE => %r{.},
      CHECK_TYPE => 'href',
      CHECK_POLICY => 'https://www.apache.org/logos/',
      CHECK_DOC => 'Projects SHOULD add a copy of their logo to https://www.apache.org/logos/ to be included in ASF homepage.',
    },

    'csp_check' => { # Custom: CSP must follow standards
      CHECK_TEXT => %r{^OK},
      CHECK_CAPTURE => nil,
      CHECK_VALIDATE => %r{^OK},
      CHECK_TYPE => 'text',
      CHECK_POLICY => 'https://infra.apache.org/tools/csp.html',
      CHECK_DOC => 'Websites must not replace the default Content-Security-Policy',
    },

  }

  # Keep the first candidate for diagnostics until we find an ASF attribution.
  def trademark_text(text, previous=nil)
    # Limit removal to the ASF copyright notice, never a following trademark sentence.
    candidate = text.sub(/\bCopyright\s+(?:©|\(c\))?[\d\s,–-]*(?:The )?Apache Software Foundation\.?/i, '').strip
    return previous if previous && !COMMON_CHECKS['trademarks'][CHECK_VALIDATE].match?(candidate)

    candidate
  end

  SITE_PASS       = 'label-success'
  SITE_WARN       = 'label-warning'
  SITE_FAIL       = 'label-danger'
  # Determine the color of a given table cell, given:
  #   - overall analysis of the sites, in particular the third column
  #     which is a list projects that successfully matched the check
  #   - list of links for the project in question
  #   - the column in question (which indicates the check being reported on)
  #   - the name of the project
  def label(analysis, links, col, name)
    if not links[col]
      # Non-PMCs don't need images
      if col == 'image' and (name == 'attic' or links['nonpmc'])
        SITE_PASS
      else
        SITE_FAIL
      end
    elsif analysis[2].include? col and not analysis[2][col].include? name
      SITE_WARN
    else
      SITE_PASS
    end
  end

  # Get hash of checks to be done for tlp | podling
  # @param tlp true if project; podling otherwise
  def get_checks(tlp = true)
    tlp ? (return TLP_CHECKS.merge(COMMON_CHECKS)) : (return PODLING_CHECKS.merge(COMMON_CHECKS))
  end

  # Get filename of check data for tlp | podling
  # @param tlp true if project; podling otherwise
  def get_filename(tlp = true)
    tlp ? (return 'site-scan.json') : (return 'pods-scan.json')
  end

  # Get URL to default filename location on server
  def get_url(is_local = true)
    is_local ? (return '../../../www/public/') : (return 'https://whimsy.apache.org/public/')
  end

  # Get check data for tlp | podling
  #   Uses a local_copy if available; w.a.o/public otherwise
  # @param tlp true if project; podling otherwise
  # @return [hash of site data, crawl_time]
  def get_sites(tlp = true)
    local_copy = File.expand_path("#{get_url(true)}#{get_filename(tlp)}", __FILE__)
    begin
      if File.exist? local_copy
        crawl_time = File.mtime(local_copy).httpdate # show time in same format as last-mod
        sites = JSON.parse(File.read(local_copy, :encoding => 'utf-8'))
      else
        require 'wunderbar'
        Wunderbar.warn "Failed to find local copy #{local_copy}"
        local_copy = "#{get_url(false)}#{get_filename(tlp)}"
        response = Net::HTTP.get_response(URI(local_copy))
        crawl_time = response['last-modified']
        sites = JSON.parse(response.body)
      end
    rescue StandardError => e
      require 'wunderbar'
      Wunderbar.warn "Failed to parse #{local_copy}: #{e.inspect} #{e.backtrace.join("\n\t")}"
        sites = {}
    end
    return sites, crawl_time
  end

  CSP_INFRA_BASE = <<-EOD.strip.gsub(%r{([.*])}, "\\\\\\1")
    'self' data: blob: 'unsafe-inline' 'unsafe-eval'
    https://www.apachecon.com/
    https://www.communityovercode.org/
    https://*.apache.org/ https://apache.org/
  EOD
  CSP_THIRD_PARTY = "https://*.scarf.sh/ ".gsub(%r{([.*])}, "\\\\\\1")

  CSP_PROJECT_DOMAINS = "(.*)" # Allow anything here (capture it)

  DEFAULT_CSP = <<-EOD.strip.gsub("\n",'').gsub(/ +/, ' ')
    default-src #{CSP_INFRA_BASE} #{CSP_THIRD_PARTY} #{CSP_PROJECT_DOMAINS};
    script-src #{CSP_INFRA_BASE} #{CSP_THIRD_PARTY} #{CSP_PROJECT_DOMAINS};
    style-src #{CSP_INFRA_BASE} #{CSP_THIRD_PARTY} #{CSP_PROJECT_DOMAINS};
    frame-ancestors 'self';
    frame-src #{CSP_INFRA_BASE} #{CSP_THIRD_PARTY} #{CSP_PROJECT_DOMAINS};
    worker-src 'self' data: blob:;
  EOD

  # CSP for main website
  WWW_CSP = <<-EOD.strip.gsub("\n",'').gsub(/ +/, ' ')
    default-src 'self' data: 'unsafe-inline'
    https://www.apachecon.com/ https://analytics.apache.org/ http://analytics.apache.org/
    https://www.youtube-nocookie.com https://www.youtube.com;
    script-src 'self' 'unsafe-inline' 'unsafe-eval'
    https://www.apachecon.com/ https://analytics.apache.org/ http://analytics.apache.org/
    https://www.youtube-nocookie.com https://www.youtube.com;
    style-src 'self' 'unsafe-inline';
    frame-ancestors 'none';
    img-src 'self' data: https://www.apache.org/ https://www.apachecon.com/;
  EOD

  DEFAULT_CSP_RE = %r{^#{DEFAULT_CSP}$}

  def _validate(site, match, key)
    # return method(match).call(site, key) if match.is_a? Symbol
    return site =~ match
  end

  # For possible later use:
  # def parse_csp(csp)
  #   ret={}
  #   csp.chomp(';').split(';').each do |part|
  #     words = part.strip.split
  #     key = words.shift
  #     ret[key] = Set.new(words)
  #   end
  #   return ret
  # end

  # process csp entries to return
  # - exact match
  # - has overrides
  # - invalid
  def process_csp(sites)
    sites.each do |site, data|
      csp = data.fetch('csp', nil)
      next if csp.nil?
      squashed = csp.gsub(/ +/, ' ') # might be null
      m = DEFAULT_CSP_RE.match(squashed)
      if m # the syntax of the CSP appears to be OK
        extras = m.captures.uniq
        if extras.size == 1
          extra1 = extras.first
          if extra1 == ''
            data['csp_check'] = 'OK'
          else
            data['csp_check'] = "Extras: #{extra1}"
          end
        else
            data['csp_check'] = "Mixed Extras - should not happen: #{extras}"
        end
      elsif data['nonpmc'] and data['uri'] =~ %r{^https://(www\.)?apache\.org/} and squashed == WWW_CSP
        data['csp_check'] = 'OK'
      else # did not match
        data['csp_check'] = "Invalid: #{squashed}"
      end
    end
  end

  # Analyze data returned from site-scan.rb by using checks[CHECK_VALIDATE] regex
  #   If value =~ CHECK_VALIDATE, SITE_PASS
  #   If value is present (presumably from CHECK_TEXT|CAPTURE), then SITE_WARN
  #   If value not present, SITE_FAIL (i.e. site-scan.rb didn't find it)
  # @param sites hash of site-scan data collected
  # @param checks to apply to sites to determine status
  # @return [overall counts, description of statuses, success listings]
  # called by site_or_pod.rb
  def analyze(sites, checks)
    process_csp sites
    success = Hash.new { |h, k| h[k] = Hash.new(&h.default_proc) }
    counts = Hash.new { |h, k| h[k] = Hash.new(&h.default_proc) }
    checks.each do |nam, check_data|
      success[nam] = sites.select { |key, site| _validate(site[nam], check_data[SiteStandards::CHECK_VALIDATE], key)  }.keys
      counts[nam][SITE_PASS] = success[nam].count
      counts[nam][SITE_WARN] = 0 # Reorder output
      counts[nam][SITE_FAIL] = sites.select { |_, site| site[nam].nil? }.count
      counts[nam][SITE_WARN] = sites.size - counts[nam][SITE_PASS] - counts[nam][SITE_FAIL]
    end

    return [
      counts, {
      SITE_PASS => '# Sites with links to primary ASF page',
      SITE_WARN => '# Sites with link, but not an expected ASF one',
      SITE_FAIL => '# Sites with no link for this topic'
      }, success
    ]
  end
end
