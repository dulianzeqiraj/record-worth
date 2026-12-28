function t = wo_table(file,sep,want)
% Reads a text table with a line of column names. Every column becomes a cell
% array of texts in t.column; t.name holds the names. Texts may stand in double
% quotes. The separator is a comma unless sep gives another one. If want is a list
% of names, only these columns are read (#3 stands for the third column).
if nargin < 2 || isempty(sep), sep = ','; end
f = fopen(file,'r','n','UTF-8');
if f < 0, error('The table %s was not found.',file); end
c = fread(f,Inf,'*char')';
fclose(f);
c = strrep(c,char(13),'');
if strncmp(c,char([239 187 191]),3), c = c(4:end); end                % mark at the start of some files
if ~isempty(c) && double(c(1)) == 65279, c = c(2:end); end
c = [regexprep(c,'\s+$','') char(10)];
cut = find(c == char(10),1);
name = wo_split(c(1:cut-1),sep);  m = numel(name);
c = c(cut+1:end);
take = 1:m;
if nargin > 2
    number = strncmp(want,'#',1);
    take = [str2double(strrep(want(number),'#','')), find(ismember(name,want(~number)))];
    take = unique(take);
end
if any(c == '"')                      % quotes are not needed if no text contains the separator
    marks = cumsum(c == sep);
    if all(diff([0 marks(c == char(10))]) == m - 1), c = c(c ~= '"'); end
end
if any(c == '"')
    lines = strsplit(c,char(10));
    lines = lines(~cellfun(@isempty,strtrim(lines)));
    v = cell(numel(lines),m);
    for i = 1:numel(lines)
        p = wo_split(lines{i},sep);
        if numel(p) ~= m, error('%s: line %d has %d entries instead of %d.',file,i+1,numel(p),m); end
        v(i,:) = p;
    end
    column = cell(1,m);
    for j = 1:m, column{j} = v(:,j); end
    column = column(take);
else
    form = repmat({'%*s'},1,m);  form(take) = {'%s'};
    column = textscan(c,[form{:}],'Delimiter',sep,'MultipleDelimsAsOne',false);
    if any(diff(cellfun(@numel,column))), error('%s: some lines do not have %d entries.',file,m); end
end
t.name = name(take);  t.number = take;  t.column = column;  t.rows = numel(column{1});
end
