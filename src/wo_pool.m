function wo_pool(p,work,part,parts)
% Runs the simulated aquifers of one part and stores them in the folder work.
% The whole set takes about six minutes on one processor.
size1 = 500;                                  % runs in a block
blocks = p.runs/size1;
mine = part:parts:blocks;
for i = mine
    file = fullfile(work,sprintf('block_%02d.mat',i));
    if exist(file,'file'), continue; end
    b = wo_block(p,(i - 1)*size1 + (1:size1));
    save('-v7',file,'b');
end
end
