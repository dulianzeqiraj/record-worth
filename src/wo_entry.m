function s = wo_entry(row,name,standard)
% Entry of a line of a table, or the standard if the column is missing or empty.
s = standard;
if isfield(row,name) && ~isempty(row.(name)), s = row.(name); end
end
