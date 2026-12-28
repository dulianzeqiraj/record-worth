function wo_fetch(code,file)
% Levels of one French well from December 1995 to December 2024 (service Hub'Eau).
% The file stays empty if the service has no reading of this time.
name = double(code);  special = ~ismember(code,['0':'9' 'A':'Z' 'a':'z' '-']);
words = num2cell(code);
for i = find(special), words{i} = sprintf('%%%02X',name(i)); end
address = ['https://hubeau.eaufrance.fr/api/v1/niveaux_nappes/chroniques.csv?code_bss=' [words{:}] ...
    '&date_debut_mesure=1995-12-01&date_fin_mesure=2024-12-31&size=20000' ...
    '&fields=date_mesure,niveau_nappe_eau,qualification,mode_obtention'];
for i = 1:4
    [words,done] = urlread(address);
    if done, break, end
    pause(5*i);
end
if ~done, error('The levels of the well %s could not be read.',code); end
f = fopen([file '.part'],'w','n','UTF-8');               % a stopped download leaves no file
fwrite(f,words);
fclose(f);
movefile([file '.part'],file);
end
