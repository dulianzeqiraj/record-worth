function d = wo_load(p,work)
% Puts the blocks of simulated aquifers together (single precision for the records).
blocks = p.runs/500;
d.goal = zeros(p.runs,1);  d.summer = d.goal;  d.T = d.goal;  d.S = d.goal;  d.share = d.goal;
for i = 1:blocks
    s = load(fullfile(work,sprintf('block_%02d.mat',i)));  b = s.b;
    if i == 1
        d.head = zeros(p.runs,size(b.head,1),size(b.head,2),'single');
        d.map = zeros(p.runs,size(b.map,1),size(b.map,2),'single');
        d.sea = zeros(p.runs,size(b.sea,1),'single');  d.rain = d.sea;
    end
    r = b.runs;
    d.goal(r) = b.goal;  d.summer(r) = b.summer;  d.T(r) = b.T;  d.S(r) = b.S;  d.share(r) = b.share;
    d.head(r,:,:) = permute(b.head,[3 1 2]);
    d.map(r,:,:) = permute(b.map,[3 1 2]);
    d.sea(r,:) = b.sea';  d.rain(r,:) = b.rain';
end
end
