function wo_summary(out,a)
% The result of a case in plain words, on the screen and in the file summary.txt.
U = numel(a.user);  K = numel(a.money);  say = {};
say{end+1} = sprintf('%d records can be planned for %d users, judged with %d members (years or runs).',a.offers,U,a.members);
if any(a.dropped), say{end+1} = sprintf('Not used, because more than one reading in ten is missing: %d records and %d goals.',a.dropped); end
say{end+1} = '';
say{end+1} = 'Error left after cross-validation, mean of the users (100%: forecast without records)';
say{end+1} = 'Largest   own plan of      one network for all users, chosen by';
say{end+1} = 'cost      every user   smallest sum   user served worst   the users one by one (combined)';
for k = 1:K
    say{end+1} = sprintf('%6.4g %10.0f%% %13.0f%% %15.0f%% %18.0f%%',a.money(k),100*[a.own(k) a.total(k,:)]/a.none); %#ok<AGROW>
end
say{end+1} = 'With own plans every user pays this cost, with a network for all they pay it together.';
say{end+1} = '';
if a.step == 0
    say{end+1} = 'No network lowers the cross-validated error. The records tell too little about the goals, or there are too few members.';
else
    p = U + a.rule;  r = a.list{p,a.step};
    say{end+1} = sprintf('Advised network: %s, %d record(s), cost %.4g.',a.plan{p},numel(r),a.money(a.step));
    for i = 1:numel(r), say{end+1} = sprintf('  %d  %s',i,a.name{r(i)}); end %#ok<AGROW>
    k = a.own_step(a.own_step > 0);
    say{end+1} = sprintf('The best plans of the single users cost %.4g together.',sum(a.money(k)));
    say{end+1} = '';
    say{end+1} = 'Test in which this choice was also repeated without each member (or tenth of the members):';
    say{end+1} = '                       error removed   loss against the best own plan';
    word = {'loses little or nothing','not decided','loses'};
    for u = 1:U
        say{end+1} = sprintf('  %-20s %8.0f%% %14.0f +- %.0f%%   %s',a.user{u},whole(a.gain(u)),whole(a.loss(u)),whole(a.unsure(u)),word{a.loses(u)+2}); %#ok<AGROW>
        if a.gain(u) <= 0, say{end} = [say{end} '; the network does not help this user']; end
    end
    say{end+1} = sprintf('  %-20s %8s  %14.0f +- %.0f%%   %s','all users','',whole(a.cost_of_all),whole(a.cost_doubt),word{a.cost_verdict+2});
    say{end+1} = '';
    ways = 'Ways out: more records in the network, a record chosen by one of the users, or a compensation.';
    if any(a.loses > 0)
        say{end+1} = ['Sharing costs at least one user something. ' ways];
    elseif a.cost_verdict > 0
        say{end+1} = ['Sharing costs the users something together, but these members do not decide who pays. ' ways];
    elseif a.cost_verdict < 0 && all(a.loses < 0)
        say{end+1} = 'Sharing costs the users next to nothing.';
    else
        say{end+1} = 'These members do not decide what sharing costs every user. Start with the advised network and repeat the test when there are more.';
    end
end
if isfield(a,'forecast') && ~isempty(a.forecast.without_readings)
    say{end+1} = sprintf('Without readings in %d: %s.',a.forecast.year,strjoin(a.forecast.without_readings,'; '));
end
words = strjoin(say,char(10));
fprintf('%s\n',words);
f = fopen(fullfile(out,'summary.txt'),'w','n','UTF-8');
fprintf(f,'%s\n',words);
fclose(f);
end

function x = whole(x)
% Per cent as a whole number, without a minus sign in front of zero.
x = round(100*x) + 0;
end
