function x = wo_number(text,where,standard)
% Number from the cell of a table. An empty cell gives the standard, if there is one.
% Anything that is not a number stops the program with the name of the cell (where).
text = strtrim(text);
if isempty(text)
    if nargin < 3, error('%s is empty. A number is needed.',where); end
    x = standard;  return
end
if any(text == ','), error('%s is "%s". Numbers need a decimal point and no other separator.',where,text); end
x = str2double(text);
if isnan(x), error('%s is "%s". A number is needed.',where,text); end
end
