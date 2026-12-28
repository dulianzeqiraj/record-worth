function wo_write_plan(out,a,c,o,w)
% Tables of the plans for other programs: records.csv, errors.csv and price.csv.
x = wo_column(c.places,'x');  y = wo_column(c.places,'y');
K = numel(a.money);  U = numel(w.name);
f = fopen(fullfile(out,'records.csv'),'w','n','UTF-8');
fprintf(f,'plan,largest cost,step,record,place,x,y,total cost\n');
for i = 1:numel(a.plan)
    for k = 1:K
        r = a.list{i,k};
        if k < K && numel(a.list{i,k+1}) > numel(r) && isequal(r,a.list{i,k+1}(1:numel(r))), continue, end   % part of the next plan
        for j = 1:numel(r)
            p = o.place(r(j));
            fprintf(f,'"%s",%.6g,%d,"%s","%s",%s,%s,%.6g\n',a.plan{i},a.money(k),j,o.name{r(j)},c.place{p},x{p},y{p},sum(o.cost(r(1:j))));
        end
    end
end
fclose(f);
f = fopen(fullfile(out,'errors.csv'),'w','n','UTF-8');
fprintf(f,'plan,largest cost,records,user,apparent error,cross-validated error\n');
for i = 1:numel(a.plan)
    for k = 1:K
        for u = 1:U
            fprintf(f,'"%s",%.6g,%d,"%s",%.4f,%.4f\n',a.plan{i},a.money(k),numel(a.list{i,k}),w.name{u},a.apparent(k,u,i),a.checked(k,u,i));
        end
    end
end
fclose(f);
f = fopen(fullfile(out,'price.csv'),'w','n','UTF-8');
fprintf(f,'plan,largest cost,records,apparent price,cross-validated price,standard error,statement\n');
for j = 1:3
    for k = 1:K
        fprintf(f,'"%s",%.6g,%d,%.4f,%.4f,%.4f,%s\n',a.plan{U+j},a.money(k),numel(a.list{U+j,k}), ...
            a.seen(k,j),a.price(k,j),a.doubt(k,j),wo_word(a.verdict(k,j)));
    end
end
fclose(f);
end
