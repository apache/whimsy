class MemberSearch < Vue
  def initialize
    @list = []
    @ready = false
    @search = ''
    @members = []
    @sortby = 'name'
    @desc = false
  end

  def mounted()
    url = 'members/index.json'
    local_var = 'roster-members'
    # start with (possibly stale) data from local storage when available
    ls_members = localStorage.getItem(local_var)
    if ls_members
      @members = JSON.parse(ls_members)
      @ready = true
      self.change(target: {value: @search})
    end

    # load fresh data from the server
    Polyfill.require(%w(Promise fetch)) do
      fetch(url, credentials: 'include').then {|response|
        response.json().then do |members|
          @members = members
          @ready = true
          self.change(target: {value: @search})
          localStorage.setItem(local_var, @members.inspect)
        end
      }.catch {|error|
        console.log error
      }
    end
  end

  def change(event)
    @search = event.target.value
    search = @search.downcase().split(' ')

    @list = @members.select do |member|
      search.all? do |part|
        member.id.include? part or
        member.name.downcase().include? part or
        (member.status || member.issue || '').downcase().include? part
      end
    end
  end

  # sort by the given column; clicking the current column reverses the order
  def sort(event)
    column = event.currentTarget.dataset.column
    if @sortby == column
      @desc = !@desc
    else
      @sortby = column
      @desc = false
    end
  end

  def sort_value(member)
    if @sortby == 'status'
      return (member.issue || member.status || '').toLowerCase()
    elsif @sortby == 'id'
      return member.id.toLowerCase()
    else
      return member.name.toLowerCase()
    end
  end

  def sorted_list()
    list = @list.slice()
    list.sort! do |a, b|
      va = self.sort_value(a)
      vb = self.sort_value(b)
      if va < vb
        -1
      elsif va > vb
        1
      else
        0
      end
    end
    list.reverse!() if @desc
    return list
  end

  def arrow(column)
    return '' unless @sortby == column
    return @desc ? " \u25BC" : " \u25B2"
  end

  def render
    _div.form_group do
      _label.control_label.col_sm_3 'Search for', for: 'search-text'
      _div.col_sm_9 do
        _div.input_group do
          _input.form_control autofocus: true, value: @search,
            onInput: self.change
          _span.input_group_addon do
            _span.glyphicon.glyphicon_user aria_label: 'Member ID or name'
          end
        end
      end
    end

    if not @ready
      _p 'loading...'
    elsif @list.length == 0 and @search.length > 0
      _p 'none found'
    elsif @search.length == 0
      _p "#{@members.length} members. Enter an id, name or status to search."
    elsif @list.length > 99
      _p "#{@list.length} entries match"
    else
      _table.table.table_hover do
        _thead do
          _tr do
            _th "id#{self.arrow('id')}", data_column: 'id',
              onClick: self.sort, style: {cursor: 'pointer'}
            _th "public name#{self.arrow('name')}", data_column: 'name',
              onClick: self.sort, style: {cursor: 'pointer'}
            _th "status#{self.arrow('status')}", data_column: 'status',
              onClick: self.sort, style: {cursor: 'pointer'}
          end
        end

        _tbody do
          self.sorted_list().each do |member|
            _tr do
              if member.ldap
                _td {_b {_a member.id, href: "committer/#{member.id}"}}
              else
                _td {_a member.id, href: "committer/#{member.id}"}
              end
              _td member.name
              if member.issue
                _td.issue member.issue
              else
                _td member.status
              end
            end
          end
        end
      end
    end
  end
end
