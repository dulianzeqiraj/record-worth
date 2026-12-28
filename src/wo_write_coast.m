function wo_write_coast(folder,p,map,Z,runs)
% Writes the case of the simulated coastal aquifer with the first runs as tables:
% runs.csv has one line for each run, items.csv tells what every column is.
%   p, map, Z   settings and results of the runs (wo_setup, wo_facts);  runs  their number
nx = p.nx/2;  ny = p.ny/2;                              % cells of the map, 250 m wide
[i,j] = ndgrid(1:2:nx,1:2:ny);  cell_ = (j(:) - 1)*nx + i(:);
name = arrayfun(@(a,b) sprintf('W%02d_%02d',a,b),i(:),j(:),'UniformOutput',false);
f = fopen(fullfile(folder,'places.csv'),'w');
fprintf(f,'place,x,y,kind\n');
for k = 1:numel(name), fprintf(f,'%s,%.1f,%.1f,logger\n',name{k},(2*i(k) - 0.5)*p.dx,(2*j(k) - 0.5)*p.dx); end
goal = {'wellfield','fields','wetland'};
for k = 1:3, fprintf(f,'%s,,,goal\n',goal{k}); end
fclose(f);
f = fopen(fullfile(folder,'items.csv'),'w');
fprintf(f,'item,place,variable,month\n');
item = {};
for k = 1:numel(name)
    for m = 1:12
        item{end+1} = sprintf('%s_%02d',name{k},m); %#ok<AGROW>
        fprintf(f,'%s,%s,level,%d\n',item{end},name{k},m - 13);
    end
end
for k = 1:3, item{end+1} = goal{k};  fprintf(f,'%s,%s,outlook,0\n',goal{k},goal{k}); end %#ok<AGROW>
fclose(f);
column = (cell_' - 1)*12 + (1:12)';
f = fopen(fullfile(folder,'runs.csv'),'w');
fprintf(f,'%s\n',strjoin(item,','));
x = [double(map(1:runs,column(:))), Z(1:runs,:)];
form = [repmat('%.3f,',1,size(x,2) - 1) '%.3f\n'];
fprintf(f,form,x');
fclose(f);
end
