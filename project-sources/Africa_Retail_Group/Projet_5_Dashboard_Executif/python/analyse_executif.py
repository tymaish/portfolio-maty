#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
================================================================================
  AFRICA RETAIL GROUP - Projet 5 : Dashboard Exécutif
================================================================================
  Script de consolidation et de tableau de bord exécutif :
  - Dashboard KPI consolidé (4 subplots : CA, EBITDA, Satisfaction, Effectifs)
  - CA par pays (carte-like chart)
  - Analyse de croissance année sur année
  - Tableau de bord exécutif (scorecard)
  - Export du résumé exécutif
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
from matplotlib.gridspec import GridSpec
plt.rcParams['font.sans-serif'] = ['Noto Serif SC', 'DejaVu Sans']
plt.rcParams['axes.unicode_minus'] = False

# ==============================================================================
# Configuration des chemins
# ==============================================================================
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
BASE_DIR = os.path.join(SCRIPT_DIR, '..', '..')
DATA_DIR = os.path.join(SCRIPT_DIR, '..', '..', 'Commun')
OUTPUT_DIR = SCRIPT_DIR

# Chemins vers les données des autres projets
DATA_PROJ1 = DATA_DIR
DATA_PROJ2 = DATA_DIR
DATA_PROJ3 = DATA_DIR
DATA_PROJ4 = DATA_DIR

os.makedirs(OUTPUT_DIR, exist_ok=True)

print("=" * 70)
print("  AFRICA RETAIL GROUP - Dashboard Exécutif")
print("=" * 70)

# ==============================================================================
# 1. CHARGEMENT DES DONNÉES DE TOUS LES PROJETS
# ==============================================================================
print("\n[1] Chargement des données consolidées...")

def charger_csv(chemin, fichier):
    """Charge un fichier CSV avec gestion d'erreur."""
    chemin_complet = os.path.join(chemin, fichier)
    try:
        df = pd.read_csv(chemin_complet, encoding='utf-8-sig')
        print(f"   {fichier} : {df.shape[0]} lignes chargées")
        return df
    except Exception as e:
        print(f"   AVERTISSEMENT : Impossible de charger {fichier} : {e}")
        return pd.DataFrame()

# Projet 1 - Ventes
ventes = charger_csv(DATA_PROJ1, 'ventes.csv')
produits = charger_csv(DATA_PROJ1, 'produits.csv')
clients = charger_csv(DATA_PROJ1, 'clients.csv')

# Projet 2 - Finance
resultats = charger_csv(DATA_PROJ2, 'resultats_mensuels.csv')
budget = charger_csv(DATA_PROJ2, 'budget.csv')
tresorerie = charger_csv(DATA_PROJ2, 'tresorerie.csv')
ratios = charger_csv(DATA_PROJ2, 'ratios_financiers.csv')

# Projet 3 - Clients
rfm = charger_csv(DATA_PROJ3, 'segmentation_rfm.csv')
scoring = charger_csv(DATA_PROJ3, 'scoring_client.csv')
satisfaction = charger_csv(DATA_PROJ3, 'satisfaction_client.csv')
campagnes = charger_csv(DATA_PROJ3, 'campagnes_marketing.csv')
retours = charger_csv(DATA_PROJ3, 'retours_produits.csv')
transactions = charger_csv(DATA_PROJ3, 'transactions_clients.csv')

# Projet 4 - RH
employes = charger_csv(DATA_PROJ4, 'employes.csv')
kpi_rh = charger_csv(DATA_PROJ4, 'kpi_rh.csv')
evaluations = charger_csv(DATA_PROJ4, 'evaluations.csv')
recrutements = charger_csv(DATA_PROJ4, 'recrutements.csv')
absenteisme = charger_csv(DATA_PROJ4, 'absenteisme.csv')

# ==============================================================================
# 2. PRÉPARATION DES DONNÉES
# ==============================================================================
print("\n[2] Préparation des données...")

# Conversion des dates
if not ventes.empty and 'Date_Vente' in ventes.columns:
    ventes['Date_Vente'] = pd.to_datetime(ventes['Date_Vente'], errors='coerce')
    ventes['Annee'] = ventes['Date_Vente'].dt.year
    ventes['Mois'] = ventes['Date_Vente'].dt.month
    ventes['Annee_Mois'] = ventes['Date_Vente'].dt.to_period('M')

if not resultats.empty and 'Periode' in resultats.columns:
    resultats['Periode_dt'] = pd.to_datetime(resultats['Periode'], format='%Y-%m', errors='coerce')
    resultats = resultats.sort_values('Periode_dt')

if not kpi_rh.empty and 'Periode' in kpi_rh.columns:
    kpi_rh['Periode_dt'] = pd.to_datetime(kpi_rh['Periode'], format='%Y-%m', errors='coerce')
    kpi_rh = kpi_rh.sort_values('Periode_dt')

if not tresorerie.empty and 'Periode' in tresorerie.columns:
    tresorerie['Periode_dt'] = pd.to_datetime(tresorerie['Periode'], format='%Y-%m', errors='coerce')
    tresorerie = tresorerie.sort_values('Periode_dt')

if not satisfaction.empty and 'Date_Sondage' in satisfaction.columns:
    satisfaction['Date_Sondage'] = pd.to_datetime(satisfaction['Date_Sondage'], errors='coerce')

# ==============================================================================
# 3. DASHBOARD KPI CONSOLIDÉ
# ==============================================================================
print("\n[3] Dashboard KPI consolidé...")

fig = plt.figure(figsize=(18, 12), constrained_layout=True)
gs = GridSpec(2, 2, figure=fig, hspace=0.3, wspace=0.3)

# --- Subplot 1 : Chiffre d'affaires mensuel ---
ax1 = fig.add_subplot(gs[0, 0])

if not resultats.empty and 'Chiffre_Affaires' in resultats.columns:
    ax1.plot(resultats['Periode'].values, resultats['Chiffre_Affaires'].values,
             marker='o', linewidth=2, color='#2196F3', markersize=3)
    ax1.fill_between(resultats['Periode'].values, resultats['Chiffre_Affaires'].values,
                     alpha=0.1, color='#2196F3')
    ax1.set_title("Chiffre d'affaires mensuel", fontsize=13, fontweight='bold')
    ax1.set_ylabel('CA (FCFA)', fontsize=10)
    ax1.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
    plt.sca(ax1)
    plt.xticks(rotation=45, ha='right', fontsize=6)
    ax1.grid(True, alpha=0.3)

    # Ajouter le KPI
    ca_total = resultats['Chiffre_Affaires'].sum()
    ca_moyen = resultats['Chiffre_Affaires'].mean()
    ax1.text(0.02, 0.95, f'CA Total : {ca_total/1e9:.1f} Md FCFA\nMoyenne : {ca_moyen/1e6:.0f} M/mois',
             transform=ax1.transAxes, fontsize=9, verticalalignment='top',
             bbox=dict(boxstyle='round', facecolor='#E3F2FD', alpha=0.8))
else:
    ax1.text(0.5, 0.5, 'Données non disponibles', ha='center', va='center',
             fontsize=12, color='gray')
    ax1.set_title("Chiffre d'affaires mensuel", fontsize=13, fontweight='bold')

# --- Subplot 2 : EBITDA mensuel ---
ax2 = fig.add_subplot(gs[0, 1])

if not resultats.empty and 'EBITDA' in resultats.columns:
    couleurs_ebitda = ['#4CAF50' if v >= 0 else '#F44336' for v in resultats['EBITDA'].values]
    ax2.bar(resultats['Periode'].values, resultats['EBITDA'].values,
            color=couleurs_ebitda, alpha=0.7)
    ax2.axhline(y=0, color='black', linewidth=0.8)
    ax2.set_title('EBITDA mensuel', fontsize=13, fontweight='bold')
    ax2.set_ylabel('EBITDA (FCFA)', fontsize=10)
    ax2.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
    plt.sca(ax2)
    plt.xticks(rotation=45, ha='right', fontsize=6)
    ax2.grid(True, axis='y', alpha=0.3)

    # Ajouter le KPI
    ebitda_total = resultats['EBITDA'].sum()
    taux_ebitda = resultats['Taux_EBITDA_Pct'].mean() if 'Taux_EBITDA_Pct' in resultats.columns else 0
    ax2.text(0.02, 0.95, f'EBITDA Total : {ebitda_total/1e9:.1f} Md\nTaux moyen : {taux_ebitda:.1f}%',
             transform=ax2.transAxes, fontsize=9, verticalalignment='top',
             bbox=dict(boxstyle='round', facecolor='#E8F5E9' if ebitda_total >= 0 else '#FFEBEE', alpha=0.8))
else:
    ax2.text(0.5, 0.5, 'Données non disponibles', ha='center', va='center',
             fontsize=12, color='gray')
    ax2.set_title('EBITDA mensuel', fontsize=13, fontweight='bold')

# --- Subplot 3 : Satisfaction client ---
ax3 = fig.add_subplot(gs[1, 0])

if not satisfaction.empty and 'NPS_Categorie' in satisfaction.columns:
    # NPS par mois
    nps_map = {'Détracteur': -1, 'Passif': 0, 'Promoteur': 1}
    satisfaction_nps = satisfaction.copy()
    satisfaction_nps['NPS_Score'] = satisfaction_nps['NPS_Categorie'].map(nps_map)
    satisfaction_nps['Annee_Mois'] = satisfaction_nps['Date_Sondage'].dt.to_period('M')

    nps_mensuel = satisfaction_nps.groupby('Annee_Mois').apply(
        lambda x: (x['NPS_Score'].value_counts().get(1, 0) -
                   x['NPS_Score'].value_counts().get(-1, 0)) / len(x) * 100,
        include_groups=False
    ).reset_index(name='NPS')

    couleurs_nps = ['#4CAF50' if v >= 0 else '#F44336' for v in nps_mensuel['NPS'].values]
    ax3.bar(nps_mensuel['Annee_Mois'].astype(str), nps_mensuel['NPS'].values,
            color=couleurs_nps, alpha=0.7)
    ax3.axhline(y=0, color='black', linewidth=0.8)
    ax3.set_title('NPS mensuel', fontsize=13, fontweight='bold')
    ax3.set_ylabel('NPS (%)', fontsize=10)
    plt.sca(ax3)
    plt.xticks(rotation=45, ha='right', fontsize=6)
    ax3.grid(True, axis='y', alpha=0.3)

    # KPI
    nps_global = (satisfaction_nps['NPS_Score'].value_counts().get(1, 0) -
                  satisfaction_nps['NPS_Score'].value_counts().get(-1, 0)) / len(satisfaction_nps) * 100
    score_moyen = satisfaction['Score_Global'].mean() if 'Score_Global' in satisfaction.columns else 0
    ax3.text(0.02, 0.95, f'NPS Global : {nps_global:.0f}%\nScore moyen : {score_moyen:.1f}/10',
             transform=ax3.transAxes, fontsize=9, verticalalignment='top',
             bbox=dict(boxstyle='round', facecolor='#FFF3E0', alpha=0.8))
else:
    ax3.text(0.5, 0.5, 'Données non disponibles', ha='center', va='center',
             fontsize=12, color='gray')
    ax3.set_title('NPS mensuel', fontsize=13, fontweight='bold')

# --- Subplot 4 : Effectifs et Turnover ---
ax4 = fig.add_subplot(gs[1, 1])

if not kpi_rh.empty:
    ax4_twin = ax4.twinx()

    if 'Effectif_Actif' in kpi_rh.columns:
        ax4.plot(kpi_rh['Periode'].values, kpi_rh['Effectif_Actif'].values,
                 marker='o', linewidth=2, color='#2196F3', markersize=3, label='Effectif')
        ax4.set_ylabel('Effectif', fontsize=10, color='#2196F3')
        ax4.tick_params(axis='y', labelcolor='#2196F3')

    if 'Taux_Turnover_Pct' in kpi_rh.columns:
        ax4_twin.plot(kpi_rh['Periode'].values, kpi_rh['Taux_Turnover_Pct'].values,
                      marker='s', linewidth=2, color='#9C27B0', markersize=3,
                      linestyle='--', label='Turnover')
        ax4_twin.set_ylabel('Turnover (%)', fontsize=10, color='#9C27B0')
        ax4_twin.tick_params(axis='y', labelcolor='#9C27B0')

    ax4.set_title('Effectifs et Turnover', fontsize=13, fontweight='bold')
    ax4.set_xlabel('Période', fontsize=10)
    plt.sca(ax4)
    plt.xticks(rotation=45, ha='right', fontsize=6)
    ax4.grid(True, alpha=0.3)

    # Légende combinée
    lines1, labels1 = ax4.get_legend_handles_labels()
    lines2, labels2 = ax4_twin.get_legend_handles_labels()
    ax4.legend(lines1 + lines2, labels1 + labels2, loc='upper left', fontsize=8)

    # KPI
    effectif_moyen = kpi_rh['Effectif_Actif'].mean() if 'Effectif_Actif' in kpi_rh.columns else 0
    turnover_moyen = kpi_rh['Taux_Turnover_Pct'].mean() if 'Taux_Turnover_Pct' in kpi_rh.columns else 0
    ax4.text(0.02, 0.95, f'Effectif moyen : {effectif_moyen:.0f}\nTurnover moyen : {turnover_moyen:.1f}%',
             transform=ax4.transAxes, fontsize=9, verticalalignment='top',
             bbox=dict(boxstyle='round', facecolor='#F3E5F5', alpha=0.8))
else:
    ax4.text(0.5, 0.5, 'Données non disponibles', ha='center', va='center',
             fontsize=12, color='gray')
    ax4.set_title('Effectifs et Turnover', fontsize=13, fontweight='bold')

fig.suptitle("AFRICA RETAIL GROUP - Tableau de Bord Exécutif", fontsize=16, fontweight='bold', y=1.02)
fig.savefig(os.path.join(OUTPUT_DIR, 'dashboard_kpi_consolide.png'), dpi=150, bbox_inches='tight')
plt.close(fig)
print("   Graphique sauvegardé : dashboard_kpi_consolide.png")

# ==============================================================================
# 4. CA PAR PAYS - CARTE-LIKE CHART
# ==============================================================================
print("\n[4] CA par pays (carte-like)...")

if not ventes.empty and 'Pays' in ventes.columns and 'Montant_Total' in ventes.columns:
    ca_pays = ventes.groupby('Pays')['Montant_Total'].sum().sort_values(ascending=False)

    # Coordonnées approximatives des capitales africaines pour le positionnement
    coord_pays = {
        'Sénégal': (14.7, -17.4),
        'Cameroun': (3.8, 11.5),
        'Mali': (12.6, -8.0),
        "Côte d'Ivoire": (5.3, -4.0),
        'Maroc': (33.6, -7.6),
        'Guinée': (9.5, -13.7),
        'Burkina Faso': (12.2, -1.5),
        'Niger': (13.5, 2.1),
        'Togo': (6.1, 1.2),
        'Bénin': (6.5, 2.3),
        'Gabon': (0.4, 9.5),
        'Congo': (-4.3, 15.3),
        'RDC': (-4.0, 21.7),
        'Tchad': (9.0, 18.7),
        'Mauritanie': (18.1, -15.9),
    }

    fig, ax = plt.subplots(figsize=(12, 10), constrained_layout=True)

    # Tracer les bulles pour chaque pays
    ca_max = ca_pays.max()
    for pays, ca in ca_pays.items():
        if pays in coord_pays:
            lat, lon = coord_pays[pays]
            # Taille de la bulle proportionnelle au CA
            taille = (ca / ca_max) * 3000
            couleur = plt.cm.YlOrRd(ca / ca_max * 0.8 + 0.1)
            ax.scatter(lon, lat, s=taille, color=couleur, alpha=0.7, edgecolors='black', linewidth=1)
            # Annotation
            if ca >= 1e9:
                texte = f'{pays}\n{ca/1e9:.1f} Md'
            else:
                texte = f'{pays}\n{ca/1e6:.0f} M'
            ax.annotate(texte, (lon, lat), fontsize=8, ha='center', va='bottom',
                        fontweight='bold', color='#333333')
        else:
            print(f"   Coordonnées non trouvées pour : {pays}")

    ax.set_title("Chiffre d'affaires par pays\n(taille proportionnelle au CA)", fontsize=14, fontweight='bold')
    ax.set_xlabel('Longitude', fontsize=10)
    ax.set_ylabel('Latitude', fontsize=10)
    ax.set_xlim(-25, 25)
    ax.set_ylim(-10, 40)
    ax.grid(True, alpha=0.3)

    # Colorbar
    sm = plt.cm.ScalarMappable(cmap='YlOrRd',
                                norm=plt.Normalize(vmin=ca_pays.min() / 1e9,
                                                   vmax=ca_pays.max() / 1e9))
    sm.set_array([])
    cbar = fig.colorbar(sm, ax=ax, shrink=0.6, pad=0.02)
    cbar.set_label('CA (Md FCFA)', fontsize=10)

    fig.savefig(os.path.join(OUTPUT_DIR, 'ca_pays_carte.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : ca_pays_carte.png")

    print("\n   CA par pays :")
    for pays, ca in ca_pays.items():
        pct = ca / ca_pays.sum() * 100
        print(f"     {pays} : {ca/1e9:.2f} Md FCFA ({pct:.1f}%)")

# ==============================================================================
# 5. ANALYSE DE CROISSANCE ANNÉE SUR ANNÉE
# ==============================================================================
print("\n[5] Analyse de croissance année sur année...")

if not resultats.empty and 'Annee' in resultats.columns:
    # Agrégation par année
    resultats_annuel = resultats.groupby('Annee').agg({
        'Chiffre_Affaires': 'sum',
        'Marge_Brute': 'sum',
        'EBITDA': 'sum',
        'Resultat_Net': 'sum',
        'Cout_Marchandises': 'sum'
    }).reset_index()

    # Calcul de la croissance
    resultats_annuel['Croissance_CA_Pct'] = resultats_annuel['Chiffre_Affaires'].pct_change() * 100
    resultats_annuel['Croissance_RN_Pct'] = resultats_annuel['Resultat_Net'].pct_change() * 100
    resultats_annuel['Marge_Brute_Pct'] = (resultats_annuel['Marge_Brute'] / resultats_annuel['Chiffre_Affaires'] * 100)
    resultats_annuel['Taux_EBITDA_Pct'] = (resultats_annuel['EBITDA'] / resultats_annuel['Chiffre_Affaires'] * 100)

    fig, axes = plt.subplots(1, 2, figsize=(16, 7), constrained_layout=True)

    # CA par année avec croissance
    annees = resultats_annuel['Annee'].astype(str)
    bars = axes[0].bar(annees, resultats_annuel['Chiffre_Affaires'],
                       color='#2196F3', edgecolor='white', alpha=0.8)
    axes[0].set_title("CA annuel avec croissance", fontsize=13, fontweight='bold')
    axes[0].set_ylabel('CA (FCFA)', fontsize=10)
    axes[0].yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))

    for i, (bar, ca, crois) in enumerate(zip(bars, resultats_annuel['Chiffre_Affaires'],
                                              resultats_annuel['Croissance_CA_Pct'])):
        axes[0].text(bar.get_x() + bar.get_width() / 2, bar.get_height() * 1.02,
                     f'{ca/1e9:.1f}Md', ha='center', fontsize=9, fontweight='bold')
        if not np.isnan(crois):
            color_crois = '#4CAF50' if crois >= 0 else '#F44336'
            axes[0].text(bar.get_x() + bar.get_width() / 2, bar.get_height() * 0.85,
                         f'{crois:+.1f}%', ha='center', fontsize=10,
                         fontweight='bold', color=color_crois)

    axes[0].grid(True, axis='y', alpha=0.3)

    # Marges par année
    largeur = 0.25
    x = np.arange(len(annees))
    axes[1].bar(x - largeur, resultats_annuel['Marge_Brute_Pct'], largeur,
                label='Marge brute (%)', color='#4CAF50', alpha=0.8)
    axes[1].bar(x, resultats_annuel['Taux_EBITDA_Pct'], largeur,
                label='Taux EBITDA (%)', color='#FF9800', alpha=0.8)
    # Calcul marge nette
    marge_nette = resultats_annuel['Resultat_Net'] / resultats_annuel['Chiffre_Affaires'] * 100
    axes[1].bar(x + largeur, marge_nette, largeur,
                label='Marge nette (%)', color='#E91E63', alpha=0.8)
    axes[1].set_xticks(x)
    axes[1].set_xticklabels(annees)
    axes[1].set_title("Marges par année", fontsize=13, fontweight='bold')
    axes[1].set_ylabel('Marge (%)', fontsize=10)
    axes[1].axhline(y=0, color='black', linewidth=0.8)
    axes[1].legend(fontsize=9)
    axes[1].grid(True, axis='y', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'croissance_annuelle.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : croissance_annuelle.png")

    print("\n   Résultats annuels :")
    for _, row in resultats_annuel.iterrows():
        crois_str = f"{row['Croissance_CA_Pct']:+.1f}%" if not np.isnan(row['Croissance_CA_Pct']) else 'N/A'
        print(f"     {int(row['Annee'])} : CA = {row['Chiffre_Affaires']/1e9:.2f} Md, "
              f"Croissance = {crois_str}, "
              f"Marge brute = {row['Marge_Brute_Pct']:.1f}%, "
              f"EBITDA = {row['Taux_EBITDA_Pct']:.1f}%")

# ==============================================================================
# 6. TABLEAU DE BORD EXÉCUTIF (SCORECARD)
# ==============================================================================
print("\n[6] Tableau de bord exécutif (scorecard)...")

# Calcul de tous les KPIs
kpi_data = {}

# --- Ventes ---
if not ventes.empty and 'Montant_Total' in ventes.columns:
    kpi_data['CA Total'] = ventes['Montant_Total'].sum()
    kpi_data['Nombre de ventes'] = len(ventes)
    kpi_data['Panier moyen'] = ventes['Montant_Total'].mean()

# --- Finance ---
if not resultats.empty:
    if 'Chiffre_Affaires' in resultats.columns:
        kpi_data['CA (résultats)'] = resultats['Chiffre_Affaires'].sum()
    if 'Resultat_Net' in resultats.columns:
        kpi_data['Résultat net'] = resultats['Resultat_Net'].sum()
    if 'EBITDA' in resultats.columns:
        kpi_data['EBITDA'] = resultats['EBITDA'].sum()
    if 'Marge_Brute' in resultats.columns and 'Chiffre_Affaires' in resultats.columns:
        kpi_data['Taux marge brute'] = resultats['Marge_Brute'].sum() / resultats['Chiffre_Affaires'].sum() * 100

if not tresorerie.empty and 'Solde_Fin' in tresorerie.columns:
    kpi_data['Solde trésorerie'] = tresorerie['Solde_Fin'].iloc[-1]

if not ratios.empty:
    if 'Ratio_Liquidite' in ratios.columns:
        kpi_data['Ratio liquidité'] = ratios['Ratio_Liquidite'].mean()
    if 'ROE_Pct' in ratios.columns:
        kpi_data['ROE moyen'] = ratios['ROE_Pct'].mean()

# --- Clients ---
if not rfm.empty:
    kpi_data['Nombre de clients'] = len(rfm)
    if 'Panier_Moyen' in rfm.columns:
        kpi_data['Panier moyen client'] = rfm['Panier_Moyen'].mean()

if not scoring.empty and 'Prob_Churn' in scoring.columns:
    kpi_data['Churn moyen'] = scoring['Prob_Churn'].mean()

if not satisfaction.empty and 'Score_Global' in satisfaction.columns:
    kpi_data['Score satisfaction'] = satisfaction['Score_Global'].mean()

# --- RH ---
if not employes.empty:
    kpi_data['Effectif total'] = len(employes)
    if 'Statut' in employes.columns:
        kpi_data['Effectif actif'] = (employes['Statut'] == 'Actif').sum()

if not kpi_rh.empty:
    if 'Taux_Turnover_Pct' in kpi_rh.columns:
        kpi_data['Turnover moyen'] = kpi_rh['Taux_Turnover_Pct'].mean()
    if 'Taux_Absenteisme_Pct' in kpi_rh.columns:
        kpi_data['Absentéisme moyen'] = kpi_rh['Taux_Absenteisme_Pct'].mean()
    if 'Performance_Moyenne' in kpi_rh.columns:
        kpi_data['Performance moyenne'] = kpi_rh['Performance_Moyenne'].mean()

# Affichage du scorecard
fig, ax = plt.subplots(figsize=(16, 10), constrained_layout=True)
ax.axis('off')

# Titre
ax.text(0.5, 0.97, "AFRICA RETAIL GROUP - SCORECARD EXÉCUTIF",
        ha='center', va='top', fontsize=18, fontweight='bold', color='#1565C0')
ax.text(0.5, 0.93, "Vue consolidée des indicateurs clés",
        ha='center', va='top', fontsize=12, color='#666666')

# Organiser les KPIs par catégorie
categories = {
    'Ventes & Revenus': ['CA Total', 'CA (résultats)', 'Nombre de ventes', 'Panier moyen', 'Panier moyen client'],
    'Profitabilité': ['Résultat net', 'EBITDA', 'Taux marge brute', 'ROE moyen', 'Ratio liquidité'],
    'Trésorerie': ['Solde trésorerie'],
    'Clients': ['Nombre de clients', 'Churn moyen', 'Score satisfaction'],
    'Ressources Humaines': ['Effectif total', 'Effectif actif', 'Turnover moyen', 'Absentéisme moyen', 'Performance moyenne']
}

couleurs_cat = {
    'Ventes & Revenus': '#E3F2FD',
    'Profitabilité': '#E8F5E9',
    'Trésorerie': '#FFF3E0',
    'Clients': '#FCE4EC',
    'Ressources Humaines': '#F3E5F5'
}

y_start = 0.87
row_height = 0.035

for cat_name, cat_kpis in categories.items():
    # En-tête de catégorie
    ax.text(0.05, y_start, cat_name, fontsize=13, fontweight='bold',
            color='#333333', transform=ax.transAxes)
    # Ligne de séparation
    ax.axhline(y=y_start - 0.01, xmin=0.05, xmax=0.95, color=couleurs_cat.get(cat_name, '#EEEEEE'),
               linewidth=15, alpha=0.5)
    y_start -= 0.02

    for kpi_name in cat_kpis:
        if kpi_name in kpi_data:
            valeur = kpi_data[kpi_name]
            # Formatage de la valeur
            if isinstance(valeur, float):
                if abs(valeur) >= 1e9:
                    valeur_str = f'{valeur/1e9:.2f} Md FCFA'
                elif abs(valeur) >= 1e6:
                    valeur_str = f'{valeur/1e6:.1f} M FCFA'
                elif abs(valeur) >= 1e3:
                    valeur_str = f'{valeur/1e3:.1f} K FCFA'
                elif kpi_name in ['Churn moyen', 'Absentéisme moyen', 'Turnover moyen']:
                    valeur_str = f'{valeur:.1f}%'
                elif kpi_name == 'Taux marge brute':
                    valeur_str = f'{valeur:.1f}%'
                elif kpi_name == 'ROE moyen':
                    valeur_str = f'{valeur:.1f}%'
                elif kpi_name in ['Score satisfaction', 'Performance moyenne']:
                    valeur_str = f'{valeur:.1f}/10' if kpi_name == 'Score satisfaction' else f'{valeur:.2f}/5'
                elif kpi_name == 'Ratio liquidité':
                    valeur_str = f'{valeur:.2f}'
                else:
                    valeur_str = f'{valeur:,.0f} FCFA'
            else:
                valeur_str = f'{valeur:,}'

            # Couleur de la valeur
            if kpi_name in ['Résultat net', 'EBITDA']:
                color_val = '#4CAF50' if valeur >= 0 else '#F44336'
            else:
                color_val = '#1565C0'

            ax.text(0.10, y_start, kpi_name, fontsize=10, color='#555555', transform=ax.transAxes)
            ax.text(0.70, y_start, valeur_str, fontsize=11, fontweight='bold',
                    color=color_val, transform=ax.transAxes)
            y_start -= row_height

    y_start -= 0.015

fig.savefig(os.path.join(OUTPUT_DIR, 'scorecard_executif.png'), dpi=150, bbox_inches='tight')
plt.close(fig)
print("   Graphique sauvegardé : scorecard_executif.png")

# ==============================================================================
# 7. EXPORT DU RÉSUMÉ EXÉCUTIF
# ==============================================================================
print("\n[7] Export du résumé exécutif...")

resume_data = []

# KPIs Ventes
if not ventes.empty and 'Montant_Total' in ventes.columns:
    resume_data.append({'Domaine': 'Ventes', 'Indicateur': 'CA Total',
                        'Valeur': ventes['Montant_Total'].sum(), 'Unité': 'FCFA'})
    resume_data.append({'Domaine': 'Ventes', 'Indicateur': 'Nombre de ventes',
                        'Valeur': len(ventes), 'Unité': 'Ventes'})
    if 'Pays' in ventes.columns:
        resume_data.append({'Domaine': 'Ventes', 'Indicateur': 'Nombre de pays',
                            'Valeur': ventes['Pays'].nunique(), 'Unité': 'Pays'})

# KPIs Finance
if not resultats.empty:
    for col in ['Chiffre_Affaires', 'Marge_Brute', 'EBITDA', 'Resultat_Net']:
        if col in resultats.columns:
            noms = {
                'Chiffre_Affaires': 'CA (résultats)',
                'Marge_Brute': 'Marge brute totale',
                'EBITDA': 'EBITDA total',
                'Resultat_Net': 'Résultat net total'
            }
            resume_data.append({'Domaine': 'Finance', 'Indicateur': noms[col],
                                'Valeur': resultats[col].sum(), 'Unité': 'FCFA'})

if not tresorerie.empty and 'Solde_Fin' in tresorerie.columns:
    resume_data.append({'Domaine': 'Finance', 'Indicateur': 'Solde trésorerie (dernier mois)',
                        'Valeur': tresorerie['Solde_Fin'].iloc[-1], 'Unité': 'FCFA'})

# KPIs Clients
if not rfm.empty:
    resume_data.append({'Domaine': 'Clients', 'Indicateur': 'Nombre de clients',
                        'Valeur': len(rfm), 'Unité': 'Clients'})
    if 'Panier_Moyen' in rfm.columns:
        resume_data.append({'Domaine': 'Clients', 'Indicateur': 'Panier moyen',
                            'Valeur': rfm['Panier_Moyen'].mean(), 'Unité': 'FCFA'})

if not scoring.empty and 'Prob_Churn' in scoring.columns:
    resume_data.append({'Domaine': 'Clients', 'Indicateur': 'Churn moyen',
                        'Valeur': scoring['Prob_Churn'].mean(), 'Unité': '%'})

if not satisfaction.empty and 'Score_Global' in satisfaction.columns:
    resume_data.append({'Domaine': 'Clients', 'Indicateur': 'Score satisfaction moyen',
                        'Valeur': satisfaction['Score_Global'].mean(), 'Unité': '/10'})

# KPIs RH
if not employes.empty:
    resume_data.append({'Domaine': 'RH', 'Indicateur': 'Effectif total',
                        'Valeur': len(employes), 'Unité': 'Employés'})
    if 'Statut' in employes.columns:
        resume_data.append({'Domaine': 'RH', 'Indicateur': 'Effectif actif',
                            'Valeur': (employes['Statut'] == 'Actif').sum(), 'Unité': 'Employés'})

if not kpi_rh.empty:
    if 'Taux_Turnover_Pct' in kpi_rh.columns:
        resume_data.append({'Domaine': 'RH', 'Indicateur': 'Turnover moyen',
                            'Valeur': kpi_rh['Taux_Turnover_Pct'].mean(), 'Unité': '%'})
    if 'Taux_Absenteisme_Pct' in kpi_rh.columns:
        resume_data.append({'Domaine': 'RH', 'Indicateur': 'Absentéisme moyen',
                            'Valeur': kpi_rh['Taux_Absenteisme_Pct'].mean(), 'Unité': '%'})

# Croissance annuelle
if not resultats.empty and 'Annee' in resultats.columns:
    resultats_annuel_export = resultats.groupby('Annee')['Chiffre_Affaires'].sum().sort_index()
    if len(resultats_annuel_export) >= 2:
        premiere_annee = resultats_annuel_export.index[0]
        derniere_annee = resultats_annuel_export.index[-1]
        ca_premiere = resultats_annuel_export.iloc[0]
        ca_derniere = resultats_annuel_export.iloc[-1]
        croissance_globale = (ca_derniere / ca_premiere - 1) * 100 if ca_premiere != 0 else 0
        resume_data.append({'Domaine': 'Croissance', 'Indicateur': f'Croissance {premiere_annee}-{derniere_annee}',
                            'Valeur': croissance_globale, 'Unité': '%'})

resume_df = pd.DataFrame(resume_data)
resume_path = os.path.join(OUTPUT_DIR, 'resume_executif.csv')
resume_df.to_csv(resume_path, index=False, encoding='utf-8-sig')
print(f"   Résumé exporté : {resume_path}")

# Afficher le résumé
print("\n   Résumé exécutif :")
for _, row in resume_df.iterrows():
    domaine = row['Domaine']
    indicateur = row['Indicateur']
    valeur = row['Valeur']
    unite = row['Unité']
    if isinstance(valeur, float):
        if abs(valeur) >= 1e9:
            val_str = f'{valeur/1e9:.2f} Md'
        elif abs(valeur) >= 1e6:
            val_str = f'{valeur/1e6:.1f} M'
        else:
            val_str = f'{valeur:.1f}'
    else:
        val_str = f'{valeur:,}'
    print(f"     [{domaine}] {indicateur} : {val_str} {unite}")

# ==============================================================================
# FIN
# ==============================================================================
print("\n" + "=" * 70)
print("  Dashboard Exécutif terminé avec succès !")
print(f"  Graphiques sauvegardés dans : {OUTPUT_DIR}")
print("=" * 70)
