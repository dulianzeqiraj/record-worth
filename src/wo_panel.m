function a = wo_panel(f,pos,letter,name)
% Axes at pos = [x y width height] in cm, with the letter and the name of the panel above.
a = axes('Parent',f,'Units','centimeters','Position',pos);
hold(a,'on');
if nargin > 2 && ~isempty(letter)
    text(0,1 + 0.30/pos(4),['(' letter ')'],'Parent',a,'Units','normalized','FontWeight','bold', ...
        'FontSize',10.5,'VerticalAlignment','baseline','HorizontalAlignment','left');
end
if nargin > 3
    text(0.62/pos(3),1 + 0.30/pos(4),name,'Parent',a,'Units','normalized', ...
        'VerticalAlignment','baseline','HorizontalAlignment','left');
end
end
