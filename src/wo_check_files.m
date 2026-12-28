function wo_check_files(folder,data)
% Looks at the settings, the table of the sources and the data files of a case before
% anything is computed. A mistake stops the program with a message that names the
% table, the row and the column.
t = open_table(folder,'settings.csv',{'name','value'});
number = {'month','first_year','last_year','forecast_year','most_cost','small','sure','near','x_from','x_to','y_from','y_to'};
known = [number, {'places_file','place_column','x_column','y_column','more_places','only'}];
name = wo_column(t,'name');  value = wo_column(t,'value');  c = struct();
for i = 1:t.rows
    one_of(name{i},known,'settings.csv: the name');
    if any(strcmp(name{i},number)), value{i} = wo_number(value{i},['settings.csv: ' name{i}]); end
    c.(name{i}) = value{i};
end
if isfield(c,'month'), one_of(sprintf('%g',c.month),strsplit(num2str(1:12)),'settings.csv: the month'); end
s = open_table(folder,'sources.csv',{'name','file','layout','variable'});
layout = wo_column(s,'layout');  runs = strcmp(layout,'runs');
for i = 1:s.rows, one_of(layout{i},{'rows','file','json','runs'},sprintf('sources.csv, row %d: the layout',i)); end
if ~all(runs)
    for key = {'month','first_year','last_year'}
        if ~isfield(c,key{1}), error('settings.csv: the row "%s" is missing.',key{1}); end
    end
    if c.last_year < c.first_year, error('settings.csv: last_year is smaller than first_year.'); end
end
places = wo_places(c,folder,data);
for i = 1:s.rows
    row = struct();
    for j = 1:numel(s.name), row.(s.name{j}) = s.column{j}{i}; end
    where = sprintf('sources.csv, row %d',i);
    wo_number(wo_entry(row,'factor','1'),[where ', column factor']);
    words = wo_entry(row,'offset','0');
    if ~any(strcmp(places.name,words)), wo_number(words,[where ', column offset (a number or a column of the places)']); end
    want = {'time','value'};
    if runs(i), want = {'items'}; elseif ~strcmp(row.layout,'file'), want{3} = 'place'; end
    if ~isempty(wo_entry(row,'flag','')), want{end+1} = 'keep'; end %#ok<AGROW>
    for key = want
        if isempty(wo_entry(row,key{1},'')), error('%s: the entry "%s" is missing.',where,key{1}); end
    end
    if runs(i), continue, end
    form = wo_entry(row,'time_format','yyyy-mm-dd');
    if isempty(strfind(form,'yyyy')) || isempty(strfind(form,'mm')) %#ok<STREMP>
        error('%s: the time format "%s" must contain yyyy and mm.',where,form);
    end
    look(row,data,places,where);
end
end

function t = open_table(folder,file,need)
t = wo_table(fullfile(folder,file));
for key = need
    if ~any(strcmp(t.name,key{1})), error('%s: the column "%s" is missing. Found: %s.',file,key{1},strjoin(t.name,', ')); end
end
end

function one_of(word,list,what)
if ~any(strcmp(word,list)), error('%s "%s" is not known. Possible: %s.',what,word,strjoin(list,', ')); end
end

function look(row,data,places,where)
% Columns and numbers of a data file; for one file per place, those of the first file.
file = row.file;
if strcmp(row.layout,'file')
    use = find(strcmp(wo_column(places,'source',row.name),row.name),1);
    if isempty(use), error('%s: no place belongs to this source.',where); end
    text = wo_column(places,wo_entry(row,'file_column','place'));  file = strrep(file,'*',text{use});
end
full = fullfile(data,file);
if ~exist(full,'file'), error('%s: the file %s was not found.',where,full); end
want = {row.time,row.value};
if ~strcmp(row.layout,'file'), want{end+1} = row.place; end
if strcmp(row.layout,'json')
    t = wo_json(full,want);
else
    sep = wo_entry(row,'separator',',');
    if strcmp(sep,'tab'), sep = char(9); elseif strcmp(sep,'semicolon'), sep = ';'; end
    t = wo_table(full,sep);
    for key = want
        if key{1}(1) ~= '#' && ~any(strcmp(t.name,key{1}))
            error('%s: the file %s has no column "%s". Found with the separator "%s": %s.',where,file,key{1},sep,strjoin(t.name,' | '));
        end
    end
end
v = wo_column(t,row.value);
bad = ~cellfun(@isempty,regexp(v,'^\s*[-+]?[\d.]*,\d+\s*$','once'));
if any(bad)
    i = find(bad,1);
    error('%s: the file %s has "%s" in the column "%s". Numbers need a decimal point.',where,file,v{i},row.value);
end
if all(isnan(str2double(v))), error('%s: the file %s has no number in the column "%s".',where,file,row.value); end
end
