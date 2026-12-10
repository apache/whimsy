#
# ASF Member List
#

_html do
  _base href: '.'
  _link rel: 'stylesheet', href: "stylesheets/app.css?#{cssmtime}"

  _body? do
    _whimsy_body(
      title: 'ASF Member List',
      breadcrumbs: {
        roster: '.',
        members: 'members'
      }
    ) do
      members = ASF.dup(ASF::Member.list)
      # ********************************************************************
      # *                             Summary                              *
      # ********************************************************************
      summary = ASF::Member.status
      _whimsy_panel_table(
        title: 'Summary - Counts of Members',
        helpblock: -> {
          _ 'Note: while the total count of members is public data, detail
          pages about individual members is '
          _span.glyphicon.glyphicon_lock :aria_hidden, class: 'text-primary', aria_label: 'ASF Members Private'
          _ ' private to the ASF.'
        }
      ) do
        _table.table.counts.members do
          _tr do
            _td((members.keys - summary.keys).length)
            _td 'Active Members'
          end

          summary.group_by(&:last).each do |category, list|
            _tr do
              _td list.count
              _td category + 's'
            end
          end
        end
      end

      _div_.main!
      _script src: "app.js?#{appmtime}"
      _.render '#main', timeout: 1 do
        _MemberSearch
      end
    end
  end
end
