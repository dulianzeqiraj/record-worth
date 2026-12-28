function wo_lines(a,x,y,words)
% Centred words around the point x, y (cm) with the same distance between all
% lines. words: one string or a cell of lines.
if ischar(words), words = {words}; end
n = numel(words);  step = 0.42;
for i = 1:n
    text(x,y + ((n + 1)/2 - i)*step - 0.115,words{i},'Parent',a,'HorizontalAlignment','center','VerticalAlignment','baseline');
end
end
