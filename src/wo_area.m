function wo_area(p,work,part,parts)
% Goals of two more users of the simulated aquifer, for the runs of one part. The
% farmers want to know the mean level of June to September in their fields, the
% nature agency the mean level of April to September in a wetland near the shore.
% Weeks are counted from 1 April. The whole set takes about six minutes.
size1 = 500;                                  % runs in a block, as in wo_pool
id = reshape(1:p.nx*p.ny,p.nx,p.ny);
field = id(p.field{1},p.field{2});  wet = id(p.wetland{1},p.wetland{2});
start = p.spin + p.rec;
for i = part:parts:p.runs/size1
    file = fullfile(work,sprintf('users_%02d.mat',i));
    if exist(file,'file'), continue; end
    member = (i - 1)*size1 + (1:size1);
    [w,g] = wo_draw(p,member);
    b.farmers = zeros(1,size1);  b.nature = b.farmers;  b.supply = b.farmers;
    well = id(p.wellx,p.welly);
    for k = 1:size1
        h = wo_flow(p,g.T(:,k),g.S(k),w,k);
        b.farmers(k) = mean(mean(h(field(:),start + (10:26))));
        b.nature(k) = mean(mean(h(wet(:),start + (1:26))));
        b.supply(k) = min(mean(h(well,start + (1:p.ahead)),1));
    end
    save('-v7',file,'b');
end
end
