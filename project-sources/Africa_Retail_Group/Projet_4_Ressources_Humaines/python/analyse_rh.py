#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
================================================================================
  AFRICA RETAIL GROUP - Projet 4 : Analyse Ressources Humaines
================================================================================
  Script d'analyse RH complet :
  - Répartition des effectifs par département
  - Distribution des salaires par département
  - Diversité genre (graphique circulaire)
  - Pyramide des âges
  - Analyse des congés
  - Tendance d'absentéisme
  - Distribution des évaluations de performance
  - Analyse des coûts de recrutement
  - Tendance du turnover
  - Export du résumé
================================================================================
"""

import os
import sys
import pandas as pd
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.font_manager as fm
try:
    fm.fontManager.addfont('/usr/share/fonts/truetype/noto-serif-sc/NotoSerifSC-Regular.ttf')
except Exception:
    pass  # police optionnelle, absente hors Linux (ex. Windows) : on garde la police par defaut
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
plt.rcParams['font.sans-serif'] = ['Noto Serif SC', 'DejaVu Sans']
plt.rcParams['axes.unicode_minus'] = False

# ==============================================================================
# Configuration des chemins
# ==============================================================================
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(SCRIPT_DIR, '..', '..', 'Commun')
OUTPUT_DIR = SCRIPT_DIR

os.makedirs(OUTPUT_DIR, exist_ok=True)

print("=" * 70)
print("  AFRICA RETAIL GROUP - Analyse Ressources Humaines")
print("=" * 70)

# ==============================================================================
# 1. CHARGEMENT DES DONNÉES
# ==============================================================================
print("\n[1] Chargement des données...")

fichiers = {
    'employes': 'employes.csv',
    'conges': 'conges.csv',
    'absenteisme': 'absenteisme.csv',
    'formations': 'formations.csv',
    'evaluations': 'evaluations.csv',
    'recrutements': 'recrutements.csv',
    'kpi_rh': 'kpi_rh.csv'
}

data = {}
for key, filename in fichiers.items():
    try:
        data[key] = pd.read_csv(os.path.join(DATA_DIR, filename), encoding='utf-8-sig')
        print(f"   {filename} : {data[key].shape[0]} lignes, {data[key].shape[1]} colonnes")
    except Exception as e:
        print(f"   ERREUR lors du chargement de {filename} : {e}")
        data[key] = pd.DataFrame()

employes = data.get('employes', pd.DataFrame())
conges = data.get('conges', pd.DataFrame())
absenteisme = data.get('absenteisme', pd.DataFrame())
formations = data.get('formations', pd.DataFrame())
evaluations = data.get('evaluations', pd.DataFrame())
recrutements = data.get('recrutements', pd.DataFrame())
kpi_rh = data.get('kpi_rh', pd.DataFrame())

if employes.empty:
    print("\n   ERREUR CRITIQUE : Impossible de charger les données employés. Arrêt.")
    sys.exit(1)

# ==============================================================================
# 2. PRÉPARATION DES DONNÉES
# ==============================================================================
print("\n[2] Préparation et nettoyage des données...")

# Vérification des valeurs manquantes
for nom, df in [('Employés', employes), ('Congés', conges), ('Absentéisme', absenteisme),
                ('Formations', formations), ('Évaluations', evaluations),
                ('Recrutements', recrutements), ('KPI RH', kpi_rh)]:
    if df.empty:
        continue
    null_count = df.isnull().sum().sum()
    dup_count = df.duplicated().sum()
    print(f"   {nom} : {null_count} valeurs manquantes, {dup_count} doublons")

# Conversion des dates
if 'Date_Embauche' in employes.columns:
    employes['Date_Embauche'] = pd.to_datetime(employes['Date_Embauche'], errors='coerce')
    employes['Anciennete_Annees'] = (pd.Timestamp.now() - employes['Date_Embauche']).dt.days / 365.25

if not conges.empty and 'Date_Debut' in conges.columns:
    conges['Date_Debut'] = pd.to_datetime(conges['Date_Debut'], errors='coerce')

if not absenteisme.empty and 'Date_Absence' in absenteisme.columns:
    absenteisme['Date_Absence'] = pd.to_datetime(absenteisme['Date_Absence'], errors='coerce')
    absenteisme['Annee_Mois'] = absenteisme['Date_Absence'].dt.to_period('M')

if not kpi_rh.empty and 'Periode' in kpi_rh.columns:
    kpi_rh['Periode_dt'] = pd.to_datetime(kpi_rh['Periode'], format='%Y-%m', errors='coerce')
    kpi_rh = kpi_rh.sort_values('Periode_dt')

# Filtrer les employés actifs
if 'Statut' in employes.columns:
    employes_actifs = employes[employes['Statut'] == 'Actif']
    print(f"   Employés actifs : {len(employes_actifs)} / {len(employes)}")
else:
    employes_actifs = employes

# ==============================================================================
# 3. RÉPARTITION DES EFFECTIFS PAR DÉPARTEMENT
# ==============================================================================
print("\n[3] Répartition des effectifs par département...")

if 'Service' in employes_actifs.columns:
    effectif_dept = employes_actifs['Service'].value_counts().sort_values(ascending=True)

    fig, axes = plt.subplots(1, 2, figsize=(14, 7), constrained_layout=True)

    # Barres horizontales
    couleurs_dept = plt.cm.Set2(np.linspace(0, 1, len(effectif_dept)))
    bars = axes[0].barh(effectif_dept.index, effectif_dept.values,
                        color=couleurs_dept, edgecolor='white')
    axes[0].set_title("Effectifs par département", fontsize=13, fontweight='bold')
    axes[0].set_xlabel('Nombre d\'employés', fontsize=10)
    for bar in bars:
        width = bar.get_width()
        axes[0].text(width + effectif_dept.max() * 0.02,
                     bar.get_y() + bar.get_height() / 2,
                     f'{int(width)}', va='center', fontsize=9, fontweight='bold')
    axes[0].grid(True, axis='x', alpha=0.3)

    # Graphique circulaire
    axes[1].pie(effectif_dept.values, labels=effectif_dept.index, autopct='%1.1f%%',
                colors=couleurs_dept, startangle=90, textprops={'fontsize': 8})
    axes[1].set_title("Répartition des effectifs", fontsize=13, fontweight='bold')

    fig.savefig(os.path.join(OUTPUT_DIR, 'effectifs_departement.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : effectifs_departement.png")

    print("\n   Effectifs par département :")
    for dept, count in effectif_dept.items():
        print(f"     {dept} : {count} employés")

# ==============================================================================
# 4. DISTRIBUTION DES SALAIRES PAR DÉPARTEMENT
# ==============================================================================
print("\n[4] Distribution des salaires par département...")

if 'Salaire_Base' in employes_actifs.columns and 'Service' in employes_actifs.columns:
    fig, axes = plt.subplots(1, 2, figsize=(14, 7), constrained_layout=True)

    # Box plot des salaires par département
    services = employes_actifs['Service'].unique()
    data_box = [employes_actifs[employes_actifs['Service'] == s]['Salaire_Base'].dropna().values
                for s in services]
    
    bp = axes[0].boxplot(data_box, tick_labels=services, patch_artist=True, vert=True)
    couleurs_box = plt.cm.Set3(np.linspace(0, 1, len(services)))
    for patch, color in zip(bp['boxes'], couleurs_box):
        patch.set_facecolor(color)
        patch.set_alpha(0.7)
    axes[0].set_title("Distribution des salaires par département", fontsize=12, fontweight='bold')
    axes[0].set_ylabel('Salaire de base (FCFA)', fontsize=10)
    axes[0].yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e3:.0f}K'))
    axes[0].tick_params(axis='x', rotation=45)
    axes[0].grid(True, axis='y', alpha=0.3)

    # Salaire moyen par département
    salaire_moy = employes_actifs.groupby('Service')['Salaire_Base'].mean().sort_values(ascending=True)
    bars = axes[1].barh(salaire_moy.index, salaire_moy.values,
                        color=plt.cm.YlOrRd(np.linspace(0.2, 0.8, len(salaire_moy))),
                        edgecolor='white')
    axes[1].set_title("Salaire moyen par département", fontsize=12, fontweight='bold')
    axes[1].set_xlabel('Salaire moyen (FCFA)', fontsize=10)
    axes[1].xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e3:.0f}K'))
    for bar in bars:
        width = bar.get_width()
        axes[1].text(width * 1.01, bar.get_y() + bar.get_height() / 2,
                     f'{width:,.0f}', va='center', fontsize=8)
    axes[1].grid(True, axis='x', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'salaires_departement.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : salaires_departement.png")

    print(f"   Salaire moyen global : {employes_actifs['Salaire_Base'].mean():,.0f} FCFA")
    print(f"   Salaire médian global : {employes_actifs['Salaire_Base'].median():,.0f} FCFA")

# ==============================================================================
# 5. DIVERSITÉ GENRE - GRAPHIQUE CIRCULAIRE
# ==============================================================================
print("\n[5] Diversité genre...")

if 'Sexe' in employes_actifs.columns:
    genre_counts = employes_actifs['Sexe'].value_counts()

    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Global
    couleurs_genre = {'M': '#2196F3', 'F': '#E91E63'}
    colors = [couleurs_genre.get(g, '#999999') for g in genre_counts.index]
    axes[0].pie(genre_counts.values, labels=genre_counts.index, autopct='%1.1f%%',
                colors=colors, startangle=90, textprops={'fontsize': 12})
    axes[0].set_title("Répartition globale H/F", fontsize=13, fontweight='bold')

    # Par département
    if 'Service' in employes_actifs.columns:
        dept_genre = employes_actifs.groupby('Service')['Sexe'].value_counts().unstack(fill_value=0)
        if 'F' in dept_genre.columns and 'M' in dept_genre.columns:
            dept_genre_pct = dept_genre.div(dept_genre.sum(axis=1), axis=0) * 100
            dept_genre_pct = dept_genre_pct.sort_values('F', ascending=True)

            axes[1].barh(dept_genre_pct.index, dept_genre_pct['F'], color='#E91E63',
                         label='Femmes', edgecolor='white')
            axes[1].barh(dept_genre_pct.index, dept_genre_pct['M'], left=dept_genre_pct['F'],
                         color='#2196F3', label='Hommes', edgecolor='white')
            axes[1].set_title("Répartition H/F par département", fontsize=12, fontweight='bold')
            axes[1].set_xlabel('Pourcentage (%)', fontsize=10)
            axes[1].legend(fontsize=9)
            axes[1].grid(True, axis='x', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'diversite_genre.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : diversite_genre.png")

    pct_femmes = genre_counts.get('F', 0) / len(employes_actifs) * 100
    print(f"   Femmes : {genre_counts.get('F', 0)} ({pct_femmes:.1f}%)")
    print(f"   Hommes : {genre_counts.get('M', 0)} ({100 - pct_femmes:.1f}%)")

# ==============================================================================
# 6. PYRAMIDE DES ÂGES
# ==============================================================================
print("\n[6] Pyramide des âges...")

if 'Age' in employes_actifs.columns and 'Sexe' in employes_actifs.columns:
    # Créer les tranches d'âge
    bins_age = [18, 25, 30, 35, 40, 45, 50, 55, 60, 70]
    labels_age = ['18-24', '25-29', '30-34', '35-39', '40-44', '45-49', '50-54', '55-59', '60+']
    employes_actifs = employes_actifs.copy()
    employes_actifs['Tranche_Age'] = pd.cut(employes_actifs['Age'], bins=bins_age,
                                             labels=labels_age, right=False)

    # Compter par tranche et sexe
    pyramide = employes_actifs.groupby(['Tranche_Age', 'Sexe'], observed=True).size().unstack(fill_value=0)
    if 'M' not in pyramide.columns:
        pyramide['M'] = 0
    if 'F' not in pyramide.columns:
        pyramide['F'] = 0

    fig, ax = plt.subplots(figsize=(10, 8), constrained_layout=True)

    y_pos = range(len(pyramide))
    # Hommes à gauche (négatif), femmes à droite
    ax.barh(y_pos, -pyramide['M'].values, color='#2196F3', label='Hommes', edgecolor='white', alpha=0.8)
    ax.barh(y_pos, pyramide['F'].values, color='#E91E63', label='Femmes', edgecolor='white', alpha=0.8)

    ax.set_yticks(y_pos)
    ax.set_yticklabels(pyramide.index)
    ax.set_title("Pyramide des âges", fontsize=14, fontweight='bold')
    ax.set_xlabel('Effectif', fontsize=11)

    # Formater l'axe x avec valeurs absolues
    max_val = max(pyramide['M'].max(), pyramide['F'].max())
    ax.set_xlim(-max_val * 1.2, max_val * 1.2)
    ax.xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{abs(int(x))}'))

    # Ajouter les valeurs
    for i, (m, f) in enumerate(zip(pyramide['M'].values, pyramide['F'].values)):
        if m > 0:
            ax.text(-m - max_val * 0.05, i, str(m), ha='right', va='center', fontsize=9, fontweight='bold', color='#1565C0')
        if f > 0:
            ax.text(f + max_val * 0.05, i, str(f), ha='left', va='center', fontsize=9, fontweight='bold', color='#C2185B')

    ax.legend(fontsize=11, loc='lower right')
    ax.grid(True, axis='x', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'pyramide_ages.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : pyramide_ages.png")

    print(f"   Âge moyen : {employes_actifs['Age'].mean():.1f} ans")
    print(f"   Âge médian : {employes_actifs['Age'].median():.1f} ans")

# ==============================================================================
# 7. ANALYSE DES CONGÉS
# ==============================================================================
print("\n[7] Analyse des congés...")

if not conges.empty:
    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Par type de congé
    if 'Type_Conge' in conges.columns:
        conge_type = conges['Type_Conge'].value_counts()
        couleurs_conge = plt.cm.Set2(np.linspace(0, 1, len(conge_type)))
        bars = axes[0].bar(conge_type.index, conge_type.values,
                           color=couleurs_conge, edgecolor='white')
        axes[0].set_title("Répartition des congés par type", fontsize=12, fontweight='bold')
        axes[0].set_ylabel('Nombre de demandes', fontsize=10)
        for bar in bars:
            height = bar.get_height()
            axes[0].text(bar.get_x() + bar.get_width() / 2, height + conge_type.max() * 0.02,
                         f'{int(height)}', ha='center', fontsize=9)
        axes[0].grid(True, axis='y', alpha=0.3)

    # Par statut
    if 'Statut' in conges.columns:
        conge_statut = conges['Statut'].value_counts()
        couleurs_statut = {'Approuvé': '#4CAF50', 'Refusé': '#F44336', 'En attente': '#FF9800'}
        colors = [couleurs_statut.get(s, '#999999') for s in conge_statut.index]
        axes[1].pie(conge_statut.values, labels=conge_statut.index, autopct='%1.1f%%',
                    colors=colors, startangle=90, textprops={'fontsize': 10})
        axes[1].set_title("Statut des demandes de congé", fontsize=12, fontweight='bold')

    fig.savefig(os.path.join(OUTPUT_DIR, 'analyse_conges.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : analyse_conges.png")

    print(f"   Nombre total de demandes : {len(conges):,}")
    if 'Duree_Jours' in conges.columns:
        print(f"   Durée moyenne des congés : {conges['Duree_Jours'].mean():.1f} jours")

# ==============================================================================
# 8. TENDANCE D'ABSENTÉISME
# ==============================================================================
print("\n[8] Tendance d'absentéisme...")

if not kpi_rh.empty and 'Taux_Absenteisme_Pct' in kpi_rh.columns:
    fig, ax1 = plt.subplots(figsize=(14, 6), constrained_layout=True)

    ax1.plot(kpi_rh['Periode'].values, kpi_rh['Taux_Absenteisme_Pct'].values,
             marker='o', linewidth=2, color='#E91E63', markersize=4, label='Taux d\'absentéisme')
    ax1.fill_between(kpi_rh['Periode'].values, kpi_rh['Taux_Absenteisme_Pct'].values,
                     alpha=0.15, color='#E91E63')
    ax1.set_ylabel('Taux d\'absentéisme (%)', fontsize=11, color='#E91E63')
    ax1.tick_params(axis='y', labelcolor='#E91E63')

    # Effectif sur axe secondaire
    if 'Effectif_Actif' in kpi_rh.columns:
        ax2 = ax1.twinx()
        ax2.plot(kpi_rh['Periode'].values, kpi_rh['Effectif_Actif'].values,
                 marker='s', linewidth=2, color='#2196F3', markersize=4,
                 linestyle='--', label='Effectif actif')
        ax2.set_ylabel('Effectif actif', fontsize=11, color='#2196F3')
        ax2.tick_params(axis='y', labelcolor='#2196F3')

    ax1.set_title("Tendance de l'absentéisme", fontsize=14, fontweight='bold')
    ax1.set_xlabel('Période', fontsize=11)
    plt.xticks(rotation=45, ha='right', fontsize=7)
    lines1, labels1 = ax1.get_legend_handles_labels()
    lines2, labels2 = ax2.get_legend_handles_labels() if 'Effectif_Actif' in kpi_rh.columns else ([], [])
    ax1.legend(lines1 + lines2, labels1 + labels2, loc='upper left', fontsize=9)
    ax1.grid(True, alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'absenteisme_tendance.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : absenteisme_tendance.png")

    print(f"   Taux d'absentéisme moyen : {kpi_rh['Taux_Absenteisme_Pct'].mean():.1f}%")
    print(f"   Taux d'absentéisme min   : {kpi_rh['Taux_Absenteisme_Pct'].min():.1f}%")
    print(f"   Taux d'absentéisme max   : {kpi_rh['Taux_Absenteisme_Pct'].max():.1f}%")

elif not absenteisme.empty and 'Annee_Mois' in absenteisme.columns:
    # Fallback : calculer à partir des données d'absence
    abs_mensuel = absenteisme.groupby('Annee_Mois').size()
    fig, ax = plt.subplots(figsize=(14, 6), constrained_layout=True)
    ax.plot(abs_mensuel.index.astype(str), abs_mensuel.values,
            marker='o', linewidth=2, color='#E91E63', markersize=4)
    ax.set_title("Nombre d'absences par mois", fontsize=14, fontweight='bold')
    ax.set_xlabel('Période', fontsize=11)
    ax.set_ylabel('Nombre d\'absences', fontsize=11)
    plt.xticks(rotation=45, ha='right', fontsize=7)
    ax.grid(True, alpha=0.3)
    fig.savefig(os.path.join(OUTPUT_DIR, 'absenteisme_tendance.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : absenteisme_tendance.png")

# ==============================================================================
# 9. DISTRIBUTION DES ÉVALUATIONS DE PERFORMANCE
# ==============================================================================
print("\n[9] Distribution des évaluations de performance...")

if not evaluations.empty and 'Score_Global' in evaluations.columns:
    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Histogramme
    axes[0].hist(evaluations['Score_Global'], bins=range(1, 7), align='left',
                 color='#4CAF50', edgecolor='white', alpha=0.8, rwidth=0.8)
    axes[0].set_title("Distribution des scores globaux", fontsize=12, fontweight='bold')
    axes[0].set_xlabel('Score global (1-5)', fontsize=10)
    axes[0].set_ylabel('Nombre d\'évaluations', fontsize=10)
    axes[0].axvline(x=evaluations['Score_Global'].mean(), color='red', linestyle='--',
                    linewidth=2, label=f'Moyenne : {evaluations["Score_Global"].mean():.2f}')
    axes[0].legend(fontsize=9)
    axes[0].grid(True, axis='y', alpha=0.3)

    # Par dimension de compétence
    dimensions = ['Competence_Technique', 'Qualite_Travail', 'Productivite',
                  'Esprit_Equipe', 'Initiative', 'Communication', 'Respect_Delais', 'Leadership']
    dimensions_dispo = [d for d in dimensions if d in evaluations.columns]
    if dimensions_dispo:
        rename_dim = {
            'Competence_Technique': 'Comp. technique',
            'Qualite_Travail': 'Qualité travail',
            'Productivite': 'Productivité',
            'Esprit_Equipe': 'Esprit d\'équipe',
            'Initiative': 'Initiative',
            'Communication': 'Communication',
            'Respect_Delais': 'Respect délais',
            'Leadership': 'Leadership'
        }
        moyennes_dim = evaluations[dimensions_dispo].mean()
        labels_dim = [rename_dim.get(d, d) for d in dimensions_dispo]

        axes[1].barh(labels_dim, moyennes_dim.values,
                     color=plt.cm.RdYlGn(np.linspace(0.2, 0.8, len(dimensions_dispo))),
                     edgecolor='white')
        axes[1].set_title("Score moyen par dimension", fontsize=12, fontweight='bold')
        axes[1].set_xlabel('Score moyen (1-5)', fontsize=10)
        axes[1].set_xlim(0, 5.5)
        for i, v in enumerate(moyennes_dim.values):
            axes[1].text(v + 0.1, i, f'{v:.2f}', va='center', fontsize=9)
        axes[1].grid(True, axis='x', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'evaluations_performance.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : evaluations_performance.png")

    print(f"   Score global moyen : {evaluations['Score_Global'].mean():.2f}/5")

    # Par département
    if 'Annee_Evaluation' in evaluations.columns:
        eval_annee = evaluations.groupby('Annee_Evaluation')['Score_Global'].mean()
        print("\n   Score moyen par année :")
        for annee, score in eval_annee.items():
            print(f"     {annee} : {score:.2f}/5")

# ==============================================================================
# 10. ANALYSE DES COÛTS DE RECRUTEMENT
# ==============================================================================
print("\n[10] Analyse des coûts de recrutement...")

if not recrutements.empty:
    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Coût par source de recrutement
    if 'Source' in recrutements.columns and 'Cout_Recrutement' in recrutements.columns:
        cout_source = recrutements.groupby('Source')['Cout_Recrutement'].mean().sort_values(ascending=True)
        couleurs_src = plt.cm.viridis(np.linspace(0.2, 0.8, len(cout_source)))
        bars = axes[0].barh(cout_source.index, cout_source.values,
                            color=couleurs_src, edgecolor='white')
        axes[0].set_title("Coût moyen de recrutement par source", fontsize=12, fontweight='bold')
        axes[0].set_xlabel('Coût moyen (FCFA)', fontsize=10)
        axes[0].xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.1f}M'))
        for bar in bars:
            width = bar.get_width()
            axes[0].text(width * 1.01, bar.get_y() + bar.get_height() / 2,
                         f'{width:,.0f}', va='center', fontsize=8)
        axes[0].grid(True, axis='x', alpha=0.3)

    # Statut des recrutements
    if 'Statut' in recrutements.columns:
        statut_counts = recrutements['Statut'].value_counts()
        couleurs_statut_r = {'Pourvu': '#4CAF50', 'En cours': '#FF9800', 'Annulé': '#F44336'}
        colors_r = [couleurs_statut_r.get(s, '#999999') for s in statut_counts.index]
        axes[1].pie(statut_counts.values, labels=statut_counts.index, autopct='%1.1f%%',
                    colors=colors_r, startangle=90, textprops={'fontsize': 10})
        axes[1].set_title("Statut des recrutements", fontsize=12, fontweight='bold')

    fig.savefig(os.path.join(OUTPUT_DIR, 'couts_recrutement.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : couts_recrutement.png")

    print(f"   Nombre total de recrutements : {len(recrutements)}")
    if 'Cout_Recrutement' in recrutements.columns:
        print(f"   Coût total de recrutement    : {recrutements['Cout_Recrutement'].sum():,.0f} FCFA")
        print(f"   Coût moyen par recrutement   : {recrutements['Cout_Recrutement'].mean():,.0f} FCFA")
    if 'Delai_Recrutement_Jours' in recrutements.columns:
        delai_moyen = recrutements['Delai_Recrutement_Jours'].dropna().mean()
        print(f"   Délai moyen de recrutement   : {delai_moyen:.0f} jours")

# ==============================================================================
# 11. TENDANCE DU TURNOVER
# ==============================================================================
print("\n[11] Tendance du turnover...")

if not kpi_rh.empty and 'Taux_Turnover_Pct' in kpi_rh.columns:
    fig, ax1 = plt.subplots(figsize=(14, 6), constrained_layout=True)

    ax1.plot(kpi_rh['Periode'].values, kpi_rh['Taux_Turnover_Pct'].values,
             marker='o', linewidth=2.5, color='#9C27B0', markersize=5, label='Taux de turnover')
    ax1.fill_between(kpi_rh['Periode'].values, kpi_rh['Taux_Turnover_Pct'].values,
                     alpha=0.15, color='#9C27B0')
    ax1.set_ylabel('Taux de turnover (%)', fontsize=11, color='#9C27B0')
    ax1.tick_params(axis='y', labelcolor='#9C27B0')

    # Départs et recrutements
    if 'Nb_Departs_Mois' in kpi_rh.columns and 'Nb_Recrutements_Mois' in kpi_rh.columns:
        ax2 = ax1.twinx()
        x_pos = np.arange(len(kpi_rh))
        largeur = 0.35
        ax2.bar(x_pos - largeur / 2, kpi_rh['Nb_Recrutements_Mois'].values, largeur,
                color='#4CAF50', alpha=0.6, label='Recrutements')
        ax2.bar(x_pos + largeur / 2, kpi_rh['Nb_Departs_Mois'].values, largeur,
                color='#F44336', alpha=0.6, label='Départs')
        ax2.set_ylabel('Nombre', fontsize=11)
        ax2.set_xticks(x_pos[::3])

    ax1.set_title("Tendance du turnover", fontsize=14, fontweight='bold')
    ax1.set_xlabel('Période', fontsize=11)
    plt.xticks(rotation=45, ha='right', fontsize=7)
    lines1, labels1 = ax1.get_legend_handles_labels()
    lines2, labels2 = ax2.get_legend_handles_labels()
    ax1.legend(lines1 + lines2, labels1 + labels2, loc='upper left', fontsize=9)
    ax1.grid(True, alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'turnover_tendance.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : turnover_tendance.png")

    print(f"   Taux de turnover moyen : {kpi_rh['Taux_Turnover_Pct'].mean():.1f}%")
    print(f"   Taux de turnover min   : {kpi_rh['Taux_Turnover_Pct'].min():.1f}%")
    print(f"   Taux de turnover max   : {kpi_rh['Taux_Turnover_Pct'].max():.1f}%")
    if 'Nb_Departs_Mois' in kpi_rh.columns:
        print(f"   Nombre total de départs : {kpi_rh['Nb_Departs_Mois'].sum()}")
    if 'Nb_Recrutements_Mois' in kpi_rh.columns:
        print(f"   Nombre total de recrutements : {kpi_rh['Nb_Recrutements_Mois'].sum()}")

# ==============================================================================
# 12. EXPORT DU RÉSUMÉ RH
# ==============================================================================
print("\n[12] Export du résumé RH...")

resume_data = []

# Effectifs
resume_data.append({'Indicateur': 'Effectif total', 'Valeur': len(employes), 'Unité': 'Employés'})
resume_data.append({'Indicateur': 'Effectif actif', 'Valeur': len(employes_actifs), 'Unité': 'Employés'})

# Diversité
if 'Sexe' in employes_actifs.columns:
    pct_f = (employes_actifs['Sexe'] == 'F').sum() / len(employes_actifs) * 100
    resume_data.append({'Indicateur': 'Pourcentage de femmes', 'Valeur': pct_f, 'Unité': '%'})

# Âge
if 'Age' in employes_actifs.columns:
    resume_data.append({'Indicateur': 'Âge moyen', 'Valeur': employes_actifs['Age'].mean(), 'Unité': 'Ans'})

# Salaire
if 'Salaire_Base' in employes_actifs.columns:
    resume_data.append({'Indicateur': 'Salaire moyen', 'Valeur': employes_actifs['Salaire_Base'].mean(), 'Unité': 'FCFA'})
    resume_data.append({'Indicateur': 'Salaire médian', 'Valeur': employes_actifs['Salaire_Base'].median(), 'Unité': 'FCFA'})

# Ancienneté
if 'Anciennete_Annees' in employes_actifs.columns:
    resume_data.append({'Indicateur': 'Ancienneté moyenne', 'Valeur': employes_actifs['Anciennete_Annees'].mean(), 'Unité': 'Années'})

# KPI RH
if not kpi_rh.empty:
    if 'Taux_Turnover_Pct' in kpi_rh.columns:
        resume_data.append({'Indicateur': 'Turnover moyen', 'Valeur': kpi_rh['Taux_Turnover_Pct'].mean(), 'Unité': '%'})
    if 'Taux_Absenteisme_Pct' in kpi_rh.columns:
        resume_data.append({'Indicateur': 'Absentéisme moyen', 'Valeur': kpi_rh['Taux_Absenteisme_Pct'].mean(), 'Unité': '%'})
    if 'Performance_Moyenne' in kpi_rh.columns:
        resume_data.append({'Indicateur': 'Performance moyenne', 'Valeur': kpi_rh['Performance_Moyenne'].mean(), 'Unité': '/5'})
    if 'Masse_Salariale' in kpi_rh.columns:
        resume_data.append({'Indicateur': 'Masse salariale moyenne/mois',
                            'Valeur': kpi_rh['Masse_Salariale'].mean(), 'Unité': 'FCFA'})

# Congés
if not conges.empty:
    resume_data.append({'Indicateur': 'Nombre de demandes de congé', 'Valeur': len(conges), 'Unité': 'Demandes'})

# Recrutements
if not recrutements.empty:
    resume_data.append({'Indicateur': 'Nombre de recrutements', 'Valeur': len(recrutements), 'Unité': 'Recrutements'})
    if 'Cout_Recrutement' in recrutements.columns:
        resume_data.append({'Indicateur': 'Coût moyen recrutement',
                            'Valeur': recrutements['Cout_Recrutement'].mean(), 'Unité': 'FCFA'})

resume_df = pd.DataFrame(resume_data)
resume_path = os.path.join(OUTPUT_DIR, 'resume_analyse_rh.csv')
resume_df.to_csv(resume_path, index=False, encoding='utf-8-sig')
print(f"   Résumé exporté : {resume_path}")

# ==============================================================================
# FIN
# ==============================================================================
print("\n" + "=" * 70)
print("  Analyse RH terminée avec succès !")
print(f"  Graphiques sauvegardés dans : {OUTPUT_DIR}")
print("=" * 70)
