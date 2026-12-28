function wo_save(folder,name,s)
% Results as a text file (JSON).
if ~exist(folder,'dir'), mkdir(folder); end
f = fopen(fullfile(folder,[name '.json']),'w');
fprintf(f,'%s\n',jsonencode(s));
fclose(f);
end
