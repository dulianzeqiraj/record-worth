function wo_land(a,file,layer)
% Map of a country in the axes a, in km of the European grid. layer 'land': sea,
% neighbours and the country as areas; layer 'lines': rivers, coasts and borders.
% file: table of the outline with the columns part, kind, longitude and latitude.
w = dlmread(file,',',1,0);
[x,y] = wo_laea(w(:,3),w(:,4));  x = x/1000;  y = y/1000;
e = [0; find(diff(w(:,1))~=0); size(w,1)];
sea = [0.80 0.89 0.95];  part = @(i) e(i)+1:e(i+1);
kind = w(e(1:end-1)+1,2);
if strcmp(layer,'land')
    set(a,'Color',sea);
    for k = [2 1]
        shade = {[1 0.995 0.975],[0.88 0.88 0.86]};
        for i = find(kind'==k)
            patch(x(part(i)),y(part(i)),shade{k},'Parent',a,'EdgeColor','none');
        end
    end
else
    for i = find(kind'==3)
        plot(a,x(part(i)),y(part(i)),'-','Color',[0.36 0.61 0.82],'LineWidth',0.8);
    end
    for i = find(kind'==4)
        patch(x(part(i)),y(part(i)),sea,'Parent',a,'EdgeColor',[0.36 0.61 0.82],'LineWidth',0.5);
    end
    for i = find(kind'==2)
        plot(a,x(part(i)),y(part(i)),'-','Color',[0.55 0.55 0.55],'LineWidth',0.5);
    end
    for i = find(kind'==1)
        wo_stroke(a,x(part(i)),y(part(i)),1.3,[0.12 0.12 0.12]);
    end
end
end
