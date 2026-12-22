% Journal de demonstration : observations fictives, sur une seule journee.
% evenement(IP, Heure, Observation).
evenement('10.0.0.1', '08:00', connexion_reussie).
evenement('10.0.0.1', '08:15', communication_detectee).
evenement('10.0.0.2', '09:00', protection_desactivee).
evenement('10.0.0.2', '09:15', configuration_modifiee).
evenement('10.0.0.5', '10:00', echecs_repetes).
evenement('10.0.0.5', '10:05', connexion_inhabituelle).
evenement('10.0.0.5', '10:10', transfert_inhabituel).
evenement('10.0.0.5', '10:15', destination_non_autorisee).
evenement('10.0.0.8', '11:00', protection_desactivee).
evenement('10.0.0.8', '11:05', activite_non_planifiee).
