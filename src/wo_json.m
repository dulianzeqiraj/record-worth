function t = wo_json(file,name)
% Table of texts from a file with a list of objects, as many data services return
% it. The list may be the file itself or its first field that contains a list.
f = fopen(file,'r','n','UTF-8');
if f < 0, error('The file %s was not found.',file); end
s = jsondecode(fread(f,Inf,'*char')');
fclose(f);
if numel(s) == 1
    field = fieldnames(s);
    k = find(cellfun(@(x) isstruct(s.(x)) || iscell(s.(x)),field),1);
    if ~isempty(k), s = s.(field{k}); end
end
if isstruct(s), s = num2cell(s); end
t.name = name;  t.number = 1:numel(name);  t.rows = numel(s);  t.column = cell(1,numel(name));
for j = 1:numel(name)
    v = repmat({''},t.rows,1);
    for i = 1:t.rows
        if isfield(s{i},name{j})
            x = s{i}.(name{j});
            if isnumeric(x), x = sprintf('%.15g',x); end
            if ischar(x), v{i} = x; end
        end
    end
    t.column{j} = v;
end
end
