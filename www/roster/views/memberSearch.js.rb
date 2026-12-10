class MemberSearch < Vue
  def initialize
    @list = []
    @ready = false
    @search_id = ''
    @search_name = ''
    @search_status = ''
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
      self.change()
    end

    # load fresh data from the server
    Polyfill.require(%w(Promise fetch)) do
      fetch(url, credentials: 'include').then {|response|
        response.json().then do |members|
          @members = members
          @ready = true
          self.change()
          localStorage.setItem(local_var, @members.inspect)
        end
      }.catch {|error|
        console.log error
      }
    end
  end

  # "quoted" text must equal the whole value; otherwise every word must match
  def match(value, query)
    query = query.downcase().strip()
    value = value.downcase()
    if query.length > 1 and query[0] == '"' and query[query.length - 1] == '"'
      return value == query.slice(1, query.length - 1)
    end
    return query.split(' ').all? {|part| value.include? part}
  end

  def update(event)
    self["search_#{event.target.dataset.field}"] = event.target.value
    self.change()
  end

  def change()
    @list = @members.select do |member|
      self.match(member.id, @search_id) and
      self.match(member.name, @search_name) and
      self.match(member.status || member.issue || '', @search_status)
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
          _input.form_control autofocus: true, value: @search_id,
            placeholder: 'id', data_field: 'id', onInput: self.update
          _input.form_control value: @search_name,
            placeholder: 'name', data_field: 'name', onInput: self.update
          _input.form_control value: @search_status,
            placeholder: 'status', data_field: 'status', onInput: self.update
        end
        _span.help_block 'Use quotes for an exact match, e.g. "Sam Ruby".'
      end
    end

    if not @ready
      _p 'loading...'
    elsif @list.length == 0 and (@search_id + @search_name + @search_status).length > 0
      _p 'none found'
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
