function p = wo_split(row,sep)
% Entries of one line of a table. A separator inside double quotes does not count.
if any(row == '"')
    inside = mod(cumsum(row == '"'),2) == 1;
    cut = [0, find(row == sep & ~inside), numel(row) + 1];
    p = cell(1,numel(cut) - 1);
    for i = 1:numel(p)
        q = strtrim(row(cut(i)+1:cut(i+1)-1));
        if numel(q) > 1 && q(1) == '"' && q(end) == '"', q = strrep(q(2:end-1),'""','"'); end
        p{i} = q;
    end
else
    p = strtrim(strsplit(row,sep,'CollapseDelimiters',false));
end
end
