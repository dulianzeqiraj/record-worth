% Figure 2. Steps of the program from the tables of a case to the statements on the cost of sharing.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
size_cm = [18.2 15.4];
f = wo_sheet(size_cm(1),size_cm(2));
a = axes('Parent',f,'Units','centimeters','Position',[0 0 size_cm],'XLim',[0 size_cm(1)],'YLim',[0 size_cm(2)],'Visible','off');
hold(a,'on');
c = wo_colors();  gray = [0.35 0.35 0.35];  plain = [0.96 0.96 0.96];
pale = @(k) 1 - 0.16*(1 - k);
x = [1.4 7.0 12.6];  w = 5.2;  m = x + w/2;
wo_box(a,[x(1) 13.3 w 1.9],{'{\bfGoals of the users}','what, where, when,','weight and limit'},pale(c.blue),c.blue);
wo_box(a,[x(2) 13.3 w 1.9],{'{\bfData}','runs of a model or','years of measurements'},pale(c.blue),c.blue);
wo_box(a,[x(3) 13.3 w 1.9],{'{\bfPossible records}','place, time, error','and cost'},pale(c.blue),c.blue);
for i = 1:3, wo_arrow(a,[m(i) m(i)],[13.3 12.6]); end
wo_box(a,[x(1) 11.3 16.4 1.3],{'Check the tables, read the files and bring all readings to one form.', ...
    'One row for every run or year: its records and the goals of all users.'},plain,gray);
wo_arrow(a,[m(2) m(2)],[11.3 10.7]);
wo_box(a,[x(1) 9.0 16.4 1.7],{'{\bfNetworks} for every amount of money', ...
    'one for each user alone; three shared ones: smallest sum of the errors, best for','the user served worst, and the own records of the users combined'},plain,gray);
wo_arrow(a,[m(1)+0.9 m(1)+0.9],[9.0 8.3]);  wo_arrow(a,[m(3)-0.9 m(3)-0.9],[9.0 8.3]);
wo_box(a,[x(1) 6.5 7.6 1.8],{'{\bfApparent price of sharing}','judged with the same runs or years','that gave the networks'},pale(c.orange),c.orange);
wo_box(a,[10.2 6.5 7.6 1.8],{'{\bfCross-validated price of sharing}','every run or year left out in turn,','all networks made again without it'},pale(c.green),c.green);
wo_arrow(a,[m(1)+0.9 m(1)+0.9 m(2)-1.0 m(2)-1.0],[6.5 6.15 6.15 5.9]);
wo_arrow(a,[m(3)-0.9 m(3)-0.9 m(2)+1.0 m(2)+1.0],[6.5 6.15 6.15 5.9]);
wo_box(a,[4.9 4.6 9.4 1.3],{'{\bfWhat does sharing cost?}','cross-validated price and its standard error'},[1 0.97 0.86],c.yellow);
wo_arrow(a,[4.9 m(1) m(1)],[5.25 5.25 4.0]);
wo_arrow(a,[m(2) m(2)],[4.6 4.0]);
wo_arrow(a,[14.3 m(3) m(3)],[5.25 5.25 4.0]);
wo_box(a,[x(1) 2.2 w 1.8],{'{\bfSmall cost shown}','share the records'},pale(c.green),c.green);
wo_box(a,[x(2) 2.2 w 1.8],{'{\bfNot decided}','share for now, repeat','with more runs or years'},plain,gray);
wo_box(a,[x(3) 2.2 w 1.8],{'{\bfCost shown}','more records, own ones','or a fair settlement'},pale(c.orange),c.orange);
for i = 1:3, wo_arrow(a,[m(i) m(i)],[2.2 1.6]); end
wo_box(a,[x(1) 0.2 16.4 1.4],{'Advised network; the whole choice repeated without each run or year: loss of','every user; forecasts of all goals and chance to pass a limit'},pale(c.blue),c.blue);
wo_arrow(a,[x(1) 0.6 0.6 x(1)],[0.9 0.9 11.95 11.95]);
text(0.32,6.4,'new data, new users: change the tables, not the program','Parent',a,'Rotation',90, ...
    'HorizontalAlignment','center','VerticalAlignment','middle');
wo_print(f,fullfile(here,'figures'),'Figure_2');
