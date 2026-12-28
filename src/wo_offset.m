function z = wo_offset(row,c)
% Number that is added to the readings of a source at every place. The column
% offset holds the number, or the name of a column of the places. With factor -1 and
% the height of the measuring point as offset, depths to water become levels.
words = wo_entry(row,'offset','0');  x = str2double(words);
if isnan(x)
    z = str2double(wo_column(c.places,words));
else
    z = x*ones(numel(c.place),1);
end
end
