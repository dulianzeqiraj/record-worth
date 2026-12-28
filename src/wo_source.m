function [day,value] = wo_source(row,data,c)
% Readings of one source for every place of the case c. The columns of the table
% sources.csv tell how the files are written:
%   layout     file: one file for each place, * in the name stands for the place or
%              for the text in the column file_column of the places
%              rows: one line for each reading, with a column for the place
%              json: a list of readings, as many data services return it
%   file       name of the file;   separator: character between the columns
%   place, time, value             names of the columns (#1 is the first one)
%   time_format                    such as yyyy-mm-dd
%   factor, offset                 value = factor*reading + offset; the offset is a
%                                  number or a column of the places, see wo_offset
%   flag, keep                     column with a mark and the mark of good readings
n = numel(c.place);
day = cell(n,1);  value = day;
sep = wo_entry(row,'separator',',');
if strcmp(sep,'tab'), sep = char(9); end
if strcmp(sep,'semicolon'), sep = ';'; end
own = wo_column(c.places,'source',row.name);
zero = wo_offset(row,c);
want = {row.time,row.value,wo_entry(row,'flag','')};
if ~strcmp(row.layout,'file'), want{end+1} = row.place; end
want = want(~cellfun(@isempty,want));
if strcmp(row.layout,'file')
    name = wo_column(c.places,wo_entry(row,'file_column','place'));
    for k = find(strcmp(own,row.name))'
        t = wo_table(fullfile(data,strrep(row.file,'*',name{k})),sep,want);
        [day{k},value{k}] = wo_readings(row,t);
        value{k} = value{k} + zero(k);
    end
    return
end
if strcmp(row.layout,'json')
    t = wo_json(fullfile(data,row.file),want);
else
    t = wo_table(fullfile(data,row.file),sep,want);
end
[d,v,use] = wo_readings(row,t);
p = wo_column(t,row.place);
[~,k] = ismember(p(use),c.place);
for i = unique(k(k > 0))'
    day{i} = d(k == i);  value{i} = v(k == i) + zero(i);
end
end
