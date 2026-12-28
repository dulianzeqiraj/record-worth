function c = wo_check_wishes(c,most)
% Checks the tables of the records and the goals of a case that was read by wo_case,
% and writes the standard into empty cells. A mistake stops the program with a
% message that names the table, the row and the column.
%   most   largest total cost of a plan
if c.members < 5, error('The case has only %d years or runs. At least 5 are needed.',c.members); end
[c.records,cost] = look(c,c.records,'records.csv',{'name','place','variable','from','to','error'});
if min(cost) > most, error('The cheapest record costs %g, but a plan may cost only %g (most_cost).',min(cost),most); end
c.goals = look(c,c.goals,'goals.csv',{'user','place','variable','from','to','what'});
end

function [t,cost] = look(c,t,file,need)
for key = need
    if ~any(strcmp(t.name,key{1})), error('%s: the column "%s" is missing. Found: %s.',file,key{1},strjoin(t.name,', ')); end
end
t = fill(t,'step','all');  t = fill(t,'cost','1');  t = fill(t,'weight','1');
place = wo_column(t,'place');  variable = wo_column(t,'variable');  from = wo_column(t,'from');  to = wo_column(t,'to');
step = wo_column(t,'step','all');  cost = ones(1,t.rows);
for i = 1:t.rows
    where = sprintf('%s, row %d',file,i);
    known(variable{i},c.variable,[where ': the variable']);
    a = wo_number(from{i},[where ', column from']);  b = wo_number(to{i},[where ', column to']);
    if b <= a, error('%s: "to" (%g) must be later than "from" (%g).',where,b,a); end
    if ~isfield(c,'model') && any([a b] ~= round([a b])), error('%s: from and to must be whole months.',where); end
    places(c.places,place{i},where);
    if strcmp(file,'records.csv')
        known(step{i},{'all','month'},[where ': the step']);
        v = wo_column(t,'error');
        if wo_number(v{i},[where ', column error']) <= 0, error('%s: the error of the instrument must be above zero.',where); end
        v = wo_column(t,'cost','1');  cost(i) = wo_number(v{i},[where ', column cost']);
        if cost(i) <= 0, error('%s: the cost must be above zero.',where); end
    else
        v = wo_column(t,'what');  known(v{i},{'mean','min','max'},[where ': the word in the column what']);
        v = wo_column(t,'limit','');
        if ~isempty(v{i}) && ~any(strcmp(c.places.name,v{i})), wo_number(v{i},[where ', column limit (a number or a column of the places)']); end
    end
end
if strcmp(file,'goals.csv')
    user = wo_column(t,'user');  v = wo_column(t,'weight','1');  weight = zeros(1,t.rows);
    for i = 1:t.rows
        weight(i) = wo_number(v{i},sprintf('%s, row %d, column weight',file,i));
        j = find(strcmp(user,user{i}),1);
        if weight(i) ~= weight(j), error('%s: the user "%s" has the weights %g and %g. A user has one weight.',file,user{i},weight(j),weight(i)); end
    end
    if any(weight < 0) || ~any(weight > 0), error('%s: the weights must not be negative, and one must be above zero.',file); end
end
end

function t = fill(t,name,standard)
j = find(strcmp(t.name,name),1);
if isempty(j), return, end
t.column{j}(cellfun(@isempty,strtrim(t.column{j}))) = {standard};
end

function known(word,list,what)
if ~any(strcmp(word,list)), error('%s "%s" is not known. Possible: %s.',what,word,strjoin(list(:)',', ')); end
end

function places(t,words,where)
% The places of a row must exist: * for all, names, or a condition on a column.
if strcmp(words,'*'), return, end
column = 'place';  i = find(words == '=',1);
if ~isempty(i), column = words(1:i-1);  words = words(i+1:end); end
if ~any(strcmp(t.name,column)), error('%s: the table of the places has no column "%s".',where,column); end
have = wo_column(t,column);
for word = strsplit(words,'|')
    if ~any(strcmp(have,word{1}))
        if strcmp(column,'place'), error('%s: the place "%s" is not in the table of the places.',where,word{1}); end
        if ~any(ismember(have,strsplit(words,'|'))), error('%s: no place has the value "%s" in the column "%s".',where,words,column); end
    end
end
end
