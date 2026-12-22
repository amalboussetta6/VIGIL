% VIGIL - Point d'entree du systeme expert.
:- ensure_loaded('interaction.pl').
:- ensure_loaded('export.pl').

vigil :-
    nl,
    writeln('========================================'),
    writeln('                 VIGIL'),
    writeln('     Intelligent Intrusion Detection'),
    writeln('========================================'),
    writeln('1. Analyser les journaux simules'),
    writeln('2. Lancer une analyse interactive'),
    writeln('0. Quitter'),
    write('Votre choix : '), flush_output,
    read_line_to_string(user_input, Choix),
    choix_menu(Choix).

choix_menu("1") :- exporter_demo.
choix_menu("2") :-
    writeln('Repondez par o (oui) ou n (non).'),
    ( saisir_observations(Observations) ->
        expliquer_tout(Observations), exporter_interactif(Observations)
    ; writeln('Consultation interrompue. Aucun nouvel export.') ).
choix_menu("0") :- writeln('Merci d avoir utilise VIGIL.').
choix_menu(end_of_file) :- writeln('Fin de la session.').
choix_menu(Choix) :-
    \+ memberchk(Choix, ["0", "1", "2", end_of_file]),
    writeln('Choix invalide. Veuillez recommencer.'), vigil.
