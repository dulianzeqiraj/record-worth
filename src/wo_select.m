function k = wo_select(places,words)
% Numbers of the places that the words of a table describe: * for all, a list of names such as
% A12|B7, or a column with a list of values such as land=forest|wetland.
if strcmp(words,'*')
    k = 1:places.rows;
    return
end
column = 'place';
i = find(words == '=',1);
if ~isempty(i), column = words(1:i-1);  words = words(i+1:end); end
k = find(ismember(wo_column(places,column),strsplit(words,'|')))';
end
