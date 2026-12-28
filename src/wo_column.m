function v = wo_column(t,name,standard)
% Column of a table as texts. A name such as #3 stands for the third column. If
% the column is missing, every row gets the text standard; without it, an error.
if ~isempty(name) && name(1) == '#'
    j = find(t.number == str2double(name(2:end)),1);
else
    j = find(strcmp(t.name,name),1);
end
if ~isempty(j)
    v = t.column{j};
elseif nargin > 2
    v = repmat({standard},t.rows,1);
else
    error('The column "%s" is missing. Found: %s.',name,strjoin(t.name,', '));
end
end
