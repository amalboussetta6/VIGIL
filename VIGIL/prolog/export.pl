% VIGIL - Export des observations, alertes et arbres de preuve en JavaScript.
:- ensure_loaded('explication.pl').
:- ensure_loaded('../data/journal_simule.pl').
:- use_module(library(http/json)).

adresses_ip(IPs) :-
    findall(IP, evenement(IP, _, _), Liste), sort(Liste, IPs).

observations_ip(IP, Observations) :-
    findall(C, evenement(IP, _, C), Liste), sort(Liste, Observations).

% Representation recursive de la preuve pour le navigateur.
preuve_json(fait(C), _{type:fait, texte:Texte}) :-
    texte_lisible(C, Texte).
preuve_json(preuve_regle(ID, Conclusion, Gravite, Enfants),
            _{type:regle, id:ID, conclusion:Texte, gravite:Gravite, enfants:JSON}) :-
    texte_lisible(Conclusion, Texte),
    maplist(preuve_json, Enfants, JSON).

% Les champs precedents sont conserves ; preuve contient l'arbre complet.
alerte_json(Observations, alerte(ID, Conclusion, Gravite, Conditions),
            _{id:ID, conclusion:Texte, gravite:Gravite,
              conditions:Conditions, preuves:Preuves, preuve:Arbre}) :-
    texte_lisible(Conclusion, Texte),
    preuve_alerte(Observations, ID, P),
    faits_preuve(P, Faits),
    maplist(texte_lisible, Faits, Preuves),
    preuve_json(P, Arbre).

etat_alertes([], normale).
etat_alertes([_ | _], suspecte).

analyse_observations(IP, Observations, Analyse) :-
    detecter_alertes(Observations, Alertes),
    etat_alertes(Alertes, Etat),
    length(Alertes, Nombre),
    maplist(alerte_json(Observations), Alertes, JSON),
    Analyse = _{ip:IP, etat:Etat, nombre_alertes:Nombre,
                observations:Observations, alertes:JSON}.

analyse_ip(IP, Analyse) :-
    observations_ip(IP, Observations),
    analyse_observations(IP, Observations, Analyse).

evenements_json(Evenements) :-
    findall(_{ip:IP, heure:Heure, observation:C, description:Texte},
            (evenement(IP, Heure, C), texte_lisible(C, Texte)), Evenements).

donnees_demo(Donnees) :-
    adresses_ip(IPs),
    evenements_json(Evenements),
    maplist(analyse_ip, IPs, Analyses),
    Donnees = _{projet:'VIGIL', mode:simulation,
                evenements:Evenements, analyses:Analyses}.

donnees_interactives(Observations, Donnees) :-
    IP = '10.0.0.99',
    analyse_observations(IP, Observations, Analyse),
    findall(_{ip:IP, heure:'Non renseignee', observation:C, description:Texte},
            (member(C, Observations), texte_lisible(C, Texte)), Evenements),
    Donnees = _{projet:'VIGIL', mode:interaction,
                evenements:Evenements, analyses:[Analyse]}.

% A executer depuis la racine du projet. Le fichier est remplace a chaque export.
ecrire_data_js(Donnees) :-
    setup_call_cleanup(
        open('web/data.js', write, Flux, [encoding(utf8)]),
        (format(Flux, 'window.VIGIL_DATA = ', []),
         json_write_dict(Flux, Donnees), format(Flux, ';~n', [])),
        close(Flux)).

confirmation_export :- writeln('Fichier web/data.js genere avec succes.').
exporter_demo :- donnees_demo(Donnees), ecrire_data_js(Donnees), confirmation_export.
exporter_interactif(Observations) :-
    donnees_interactives(Observations, Donnees),
    ecrire_data_js(Donnees), confirmation_export.
