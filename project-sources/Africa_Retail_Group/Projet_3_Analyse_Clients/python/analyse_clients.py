#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
================================================================================
  AFRICA RETAIL GROUP - Projet 3 : Analyse Clients
================================================================================
  Script d'analyse client complète :
  - Distribution des segments RFM
  - Distribution de la probabilité de churn
  - Tendance NPS (satisfaction client)
  - Analyse ROI des campagnes marketing
  - Analyse du taux de retour
  - Valeur vie client par segment
  - Distribution de la fréquence d'achat
  - Heatmap de corrélation (dimensions satisfaction)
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
print("  AFRICA RETAIL GROUP - Analyse Clients")
print("=" * 70)

# ==============================================================================
# 1. CHARGEMENT DES DONNÉES
# ==============================================================================
print("\n[1] Chargement des données...")

fichiers = {
    'transactions': 'transactions_clients.csv',
    'rfm': 'segmentation_rfm.csv',
    'scoring': 'scoring_client.csv',
    'campagnes': 'campagnes_marketing.csv',
    'satisfaction': 'satisfaction_client.csv',
    'retours': 'retours_produits.csv'
}

data = {}
for key, filename in fichiers.items():
    try:
        data[key] = pd.read_csv(os.path.join(DATA_DIR, filename), encoding='utf-8-sig')
        print(f"   {filename} : {data[key].shape[0]} lignes, {data[key].shape[1]} colonnes")
    except Exception as e:
        print(f"   ERREUR lors du chargement de {filename} : {e}")
        data[key] = pd.DataFrame()

transactions = data.get('transactions', pd.DataFrame())
rfm = data.get('rfm', pd.DataFrame())
scoring = data.get('scoring', pd.DataFrame())
campagnes = data.get('campagnes', pd.DataFrame())
satisfaction = data.get('satisfaction', pd.DataFrame())
retours = data.get('retours', pd.DataFrame())

# ==============================================================================
# 2. PRÉPARATION DES DONNÉES
# ==============================================================================
print("\n[2] Préparation et nettoyage des données...")

# Vérification des valeurs manquantes
for nom, df in [('Transactions', transactions), ('RFM', rfm), ('Scoring', scoring),
                ('Campagnes', campagnes), ('Satisfaction', satisfaction), ('Retours', retours)]:
    if df.empty:
        continue
    null_count = df.isnull().sum().sum()
    dup_count = df.duplicated().sum()
    print(f"   {nom} : {null_count} valeurs manquantes, {dup_count} doublons")

# Conversion des dates
if not transactions.empty and 'Date_Transaction' in transactions.columns:
    transactions['Date_Transaction'] = pd.to_datetime(transactions['Date_Transaction'], errors='coerce')
    transactions['Annee_Mois'] = transactions['Date_Transaction'].dt.to_period('M')

if not satisfaction.empty and 'Date_Sondage' in satisfaction.columns:
    satisfaction['Date_Sondage'] = pd.to_datetime(satisfaction['Date_Sondage'], errors='coerce')
    satisfaction['Annee_Mois'] = satisfaction['Date_Sondage'].dt.to_period('M')

if not campagnes.empty and 'Date_Debut' in campagnes.columns:
    campagnes['Date_Debut'] = pd.to_datetime(campagnes['Date_Debut'], errors='coerce')
    campagnes['Annee_Mois'] = campagnes['Date_Debut'].dt.to_period('M')

if not retours.empty and 'Date_Retour' in retours.columns:
    retours['Date_Retour'] = pd.to_datetime(retours['Date_Retour'], errors='coerce')
    retours['Annee_Mois'] = retours['Date_Retour'].dt.to_period('M')

# ==============================================================================
# 3. DISTRIBUTION DES SEGMENTS RFM
# ==============================================================================
print("\n[3] Distribution des segments RFM...")

if not rfm.empty and 'Segment_RFM' in rfm.columns:
    seg_counts = rfm['Segment_RFM'].value_counts().sort_values(ascending=True)

    fig, axes = plt.subplots(1, 2, figsize=(14, 7), constrained_layout=True)

    # Barres horizontales
    couleurs_seg = plt.cm.Set2(np.linspace(0, 1, len(seg_counts)))
    bars = axes[0].barh(seg_counts.index, seg_counts.values, color=couleurs_seg, edgecolor='white')
    axes[0].set_title("Distribution des segments RFM", fontsize=13, fontweight='bold')
    axes[0].set_xlabel('Nombre de clients', fontsize=10)
    for bar in bars:
        width = bar.get_width()
        axes[0].text(width + seg_counts.max() * 0.02,
                     bar.get_y() + bar.get_height() / 2,
                     f'{int(width):,}', va='center', fontsize=9)
    axes[0].grid(True, axis='x', alpha=0.3)

    # Graphique circulaire
    axes[1].pie(seg_counts.values, labels=seg_counts.index, autopct='%1.1f%%',
                colors=couleurs_seg, startangle=90, textprops={'fontsize': 8})
    axes[1].set_title("Répartition des segments RFM", fontsize=13, fontweight='bold')

    fig.savefig(os.path.join(OUTPUT_DIR, 'segments_rfm.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : segments_rfm.png")

    # Statistiques par segment
    if 'Montant_Total' in rfm.columns:
        print("\n   Statistiques par segment RFM :")
        stats_seg = rfm.groupby('Segment_RFM').agg(
            Nb_Clients=('ID_Client', 'count'),
            CA_Total=('Montant_Total', 'sum'),
            Panier_Moyen=('Panier_Moyen', 'mean'),
            Frequence_Moy=('Frequence', 'mean')
        ).round(0)
        print(stats_seg.to_string())

# ==============================================================================
# 4. DISTRIBUTION DE LA PROBABILITÉ DE CHURN
# ==============================================================================
print("\n[4] Distribution de la probabilité de churn...")

if not scoring.empty and 'Prob_Churn' in scoring.columns:
    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Histogramme
    axes[0].hist(scoring['Prob_Churn'], bins=30, color='#E91E63', edgecolor='white', alpha=0.8)
    axes[0].axvline(x=scoring['Prob_Churn'].mean(), color='black', linestyle='--',
                    linewidth=2, label=f'Moyenne : {scoring["Prob_Churn"].mean():.1f}%')
    axes[0].set_title("Distribution de la probabilité de churn", fontsize=12, fontweight='bold')
    axes[0].set_xlabel('Probabilité de churn (%)', fontsize=10)
    axes[0].set_ylabel('Nombre de clients', fontsize=10)
    axes[0].legend(fontsize=9)
    axes[0].grid(True, alpha=0.3)

    # Par niveau de fidélité
    if 'Niveau_Fidelite' in scoring.columns:
        churn_par_niveau = scoring.groupby('Niveau_Fidelite')['Prob_Churn'].mean().sort_values()
        couleurs_fidelite = ['#FFD700', '#C0C0C0', '#CD7F32', '#2196F3', '#4CAF50']
        bars = axes[1].bar(churn_par_niveau.index, churn_par_niveau.values,
                           color=couleurs_fidelite[:len(churn_par_niveau)], edgecolor='white')
        axes[1].set_title("Probabilité de churn par niveau de fidélité", fontsize=12, fontweight='bold')
        axes[1].set_ylabel('Probabilité de churn moyenne (%)', fontsize=10)
        for bar in bars:
            height = bar.get_height()
            axes[1].text(bar.get_x() + bar.get_width() / 2, height + 1,
                         f'{height:.1f}%', ha='center', fontsize=9, fontweight='bold')
        axes[1].grid(True, axis='y', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'churn_distribution.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : churn_distribution.png")

    # Statistiques churn
    print(f"   Probabilité de churn moyenne : {scoring['Prob_Churn'].mean():.1f}%")
    print(f"   Clients à haut risque (>50%)  : {(scoring['Prob_Churn'] > 50).sum():,}")
    print(f"   Clients à faible risque (<20%): {(scoring['Prob_Churn'] < 20).sum():,}")

# ==============================================================================
# 5. TENDANCE NPS (SATISFACTION CLIENT)
# ==============================================================================
print("\n[5] Tendance NPS (satisfaction client)...")

if not satisfaction.empty and 'NPS_Categorie' in satisfaction.columns:
    # Calcul du NPS par mois
    satisfaction_nps = satisfaction.copy()

    # Encoder NPS : Détracteur=-1, Passif=0, Promoteur=1
    nps_map = {'Détracteur': -1, 'Passif': 0, 'Promoteur': 1}
    satisfaction_nps['NPS_Score'] = satisfaction_nps['NPS_Categorie'].map(nps_map)

    if 'Annee_Mois' in satisfaction_nps.columns:
        nps_mensuel = satisfaction_nps.groupby('Annee_Mois').apply(
            lambda x: (x['NPS_Score'].value_counts().get(1, 0) -
                       x['NPS_Score'].value_counts().get(-1, 0)) / len(x) * 100,
            include_groups=False
        ).reset_index(name='NPS')

        fig, ax = plt.subplots(figsize=(14, 6), constrained_layout=True)
        couleurs_nps = ['#4CAF50' if v >= 0 else '#F44336' for v in nps_mensuel['NPS'].values]
        ax.bar(nps_mensuel['Annee_Mois'].astype(str), nps_mensuel['NPS'].values,
               color=couleurs_nps, alpha=0.8, edgecolor='white')
        ax.axhline(y=0, color='black', linewidth=1)
        ax.axhline(y=50, color='green', linewidth=0.8, linestyle='--', alpha=0.5, label='NPS Excellent (50)')
        ax.axhline(y=-50, color='red', linewidth=0.8, linestyle='--', alpha=0.5, label='NPS Critique (-50)')
        ax.set_title("Évolution du NPS mensuel", fontsize=14, fontweight='bold')
        ax.set_xlabel('Période', fontsize=11)
        ax.set_ylabel('NPS (%)', fontsize=11)
        plt.xticks(rotation=45, ha='right', fontsize=7)
        ax.legend(fontsize=9)
        ax.grid(True, axis='y', alpha=0.3)
        fig.savefig(os.path.join(OUTPUT_DIR, 'nps_tendance.png'), dpi=150)
        plt.close(fig)
        print("   Graphique sauvegardé : nps_tendance.png")

    # Répartition NPS globale
    nps_repartition = satisfaction['NPS_Categorie'].value_counts()
    print(f"\n   Répartition NPS globale :")
    for cat, count in nps_repartition.items():
        print(f"     {cat} : {count:,} ({count/len(satisfaction)*100:.1f}%)")

    # Score global moyen
    if 'Score_Global' in satisfaction.columns:
        print(f"   Score global moyen : {satisfaction['Score_Global'].mean():.1f}/10")

# ==============================================================================
# 6. ANALYSE ROI DES CAMPAGNES MARKETING
# ==============================================================================
print("\n[6] Analyse ROI des campagnes marketing...")

if not campagnes.empty:
    fig, axes = plt.subplots(2, 2, figsize=(14, 10), constrained_layout=True)

    # ROI par type de campagne
    if 'Type_Campagne' in campagnes.columns and 'ROI_Pct' in campagnes.columns:
        roi_type = campagnes.groupby('Type_Campagne')['ROI_Pct'].mean().sort_values()
        couleurs_camp = plt.cm.RdYlGn(np.linspace(0, 1, len(roi_type)))
        bars = axes[0, 0].barh(roi_type.index, roi_type.values, color=couleurs_camp, edgecolor='white')
        axes[0, 0].axvline(x=0, color='black', linewidth=0.8)
        axes[0, 0].set_title("ROI moyen par type de campagne", fontsize=11, fontweight='bold')
        axes[0, 0].set_xlabel('ROI (%)', fontsize=9)
        axes[0, 0].grid(True, axis='x', alpha=0.3)

    # ROI par objectif
    if 'Objectif' in campagnes.columns and 'ROI_Pct' in campagnes.columns:
        roi_objectif = campagnes.groupby('Objectif')['ROI_Pct'].mean().sort_values()
        couleurs_obj = plt.cm.RdYlGn(np.linspace(0, 1, len(roi_objectif)))
        bars = axes[0, 1].barh(roi_objectif.index, roi_objectif.values, color=couleurs_obj, edgecolor='white')
        axes[0, 1].axvline(x=0, color='black', linewidth=0.8)
        axes[0, 1].set_title("ROI moyen par objectif", fontsize=11, fontweight='bold')
        axes[0, 1].set_xlabel('ROI (%)', fontsize=9)
        axes[0, 1].grid(True, axis='x', alpha=0.3)

    # Taux de conversion vs Taux de réponse
    if all(c in campagnes.columns for c in ['Taux_Reponse_Pct', 'Taux_Conversion_Pct', 'Type_Campagne']):
        for i, typ in enumerate(campagnes['Type_Campagne'].unique()[:6]):
            data_typ = campagnes[campagnes['Type_Campagne'] == typ]
            axes[1, 0].scatter(data_typ['Taux_Reponse_Pct'], data_typ['Taux_Conversion_Pct'],
                               alpha=0.6, s=50, label=typ)
        axes[1, 0].set_title("Taux de réponse vs Taux de conversion", fontsize=11, fontweight='bold')
        axes[1, 0].set_xlabel('Taux de réponse (%)', fontsize=9)
        axes[1, 0].set_ylabel('Taux de conversion (%)', fontsize=9)
        axes[1, 0].legend(fontsize=7, loc='upper left')
        axes[1, 0].grid(True, alpha=0.3)

    # Budget vs Revenu généré
    if all(c in campagnes.columns for c in ['Budget_FCFA', 'Revenu_Genere']):
        axes[1, 1].scatter(campagnes['Budget_FCFA'], campagnes['Revenu_Genere'],
                           alpha=0.6, s=50, color='#2196F3')
        max_val = max(campagnes['Budget_FCFA'].max(), campagnes['Revenu_Genere'].max())
        axes[1, 1].plot([0, max_val], [0, max_val], 'r--', alpha=0.5, label='Seuil de rentabilité')
        axes[1, 1].set_title("Budget vs Revenu généré", fontsize=11, fontweight='bold')
        axes[1, 1].set_xlabel('Budget (FCFA)', fontsize=9)
        axes[1, 1].set_ylabel('Revenu généré (FCFA)', fontsize=9)
        axes[1, 1].xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
        axes[1, 1].yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
        axes[1, 1].legend(fontsize=8)
        axes[1, 1].grid(True, alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'roi_campagnes.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : roi_campagnes.png")

    # Statistiques campagnes
    print(f"   Nombre total de campagnes : {len(campagnes)}")
    if 'ROI_Pct' in campagnes.columns:
        print(f"   ROI moyen                : {campagnes['ROI_Pct'].mean():.1f}%")
        campagnes_rentables = (campagnes['ROI_Pct'] > 0).sum()
        print(f"   Campagnes rentables      : {campagnes_rentables} / {len(campagnes)}")
    if 'Taux_Conversion_Pct' in campagnes.columns:
        print(f"   Taux de conversion moyen : {campagnes['Taux_Conversion_Pct'].mean():.2f}%")

# ==============================================================================
# 7. ANALYSE DU TAUX DE RETOUR
# ==============================================================================
print("\n[7] Analyse du taux de retour...")

if not retours.empty:
    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Retours par motif
    if 'Motif' in retours.columns:
        retours_motif = retours['Motif'].value_counts()
        couleurs_motif = plt.cm.Set3(np.linspace(0, 1, len(retours_motif)))
        axes[0].barh(retours_motif.index, retours_motif.values,
                     color=couleurs_motif, edgecolor='white')
        axes[0].set_title("Retours par motif", fontsize=12, fontweight='bold')
        axes[0].set_xlabel('Nombre de retours', fontsize=10)
        for i, v in enumerate(retours_motif.values):
            axes[0].text(v + retours_motif.max() * 0.02, i, f'{v:,}', va='center', fontsize=9)
        axes[0].grid(True, axis='x', alpha=0.3)

    # Délai de traitement
    if 'Delai_Traitement_Jours' in retours.columns:
        axes[1].hist(retours['Delai_Traitement_Jours'], bins=20,
                     color='#FF9800', edgecolor='white', alpha=0.8)
        axes[1].axvline(x=retours['Delai_Traitement_Jours'].mean(), color='red', linestyle='--',
                        linewidth=2, label=f'Moyenne : {retours["Delai_Traitement_Jours"].mean():.1f} jours')
        axes[1].set_title("Distribution du délai de traitement des retours", fontsize=12, fontweight='bold')
        axes[1].set_xlabel('Délai (jours)', fontsize=10)
        axes[1].set_ylabel('Nombre de retours', fontsize=10)
        axes[1].legend(fontsize=9)
        axes[1].grid(True, alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'taux_retour.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : taux_retour.png")

    print(f"   Nombre total de retours : {len(retours):,}")
    if 'Montant_Remboursement' in retours.columns:
        print(f"   Montant total remboursé : {retours['Montant_Remboursement'].sum():,.0f} FCFA")
    if 'Delai_Traitement_Jours' in retours.columns:
        print(f"   Délai moyen de traitement : {retours['Delai_Traitement_Jours'].mean():.1f} jours")

# ==============================================================================
# 8. VALEUR VIE CLIENT PAR SEGMENT
# ==============================================================================
print("\n[8] Valeur vie client par segment...")

if not rfm.empty and 'Segment_RFM' in rfm.columns:
    # CLV estimé = Montant_Total (proxy pour la valeur vie)
    if 'Montant_Total' in rfm.columns:
        clv_segment = rfm.groupby('Segment_RFM').agg(
            CLV_Moyen=('Montant_Total', 'mean'),
            CLV_Total=('Montant_Total', 'sum'),
            Nb_Clients=('ID_Client', 'count'),
            Frequence_Moy=('Frequence', 'mean')
        ).sort_values('CLV_Moyen', ascending=True)

        fig, axes = plt.subplots(1, 2, figsize=(14, 7), constrained_layout=True)

        # CLV moyen par segment
        couleurs_clv = plt.cm.YlOrRd(np.linspace(0.2, 0.9, len(clv_segment)))
        bars = axes[0].barh(clv_segment.index, clv_segment['CLV_Moyen'],
                            color=couleurs_clv, edgecolor='white')
        axes[0].set_title("Valeur vie client moyenne par segment", fontsize=12, fontweight='bold')
        axes[0].set_xlabel('CLV moyen (FCFA)', fontsize=10)
        axes[0].xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e3:.0f}K'))
        for bar in bars:
            width = bar.get_width()
            axes[0].text(width * 1.01, bar.get_y() + bar.get_height() / 2,
                         f'{width:,.0f}', va='center', fontsize=8)
        axes[0].grid(True, axis='x', alpha=0.3)

        # CLV total par segment
        bars2 = axes[1].barh(clv_segment.index, clv_segment['CLV_Total'],
                             color=couleurs_clv, edgecolor='white')
        axes[1].set_title("Valeur vie client totale par segment", fontsize=12, fontweight='bold')
        axes[1].set_xlabel('CLV total (FCFA)', fontsize=10)
        axes[1].xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))
        for bar in bars2:
            width = bar.get_width()
            axes[1].text(width * 1.01, bar.get_y() + bar.get_height() / 2,
                         f'{width/1e9:.2f} Md', va='center', fontsize=8)
        axes[1].grid(True, axis='x', alpha=0.3)

        fig.savefig(os.path.join(OUTPUT_DIR, 'clv_segment.png'), dpi=150)
        plt.close(fig)
        print("   Graphique sauvegardé : clv_segment.png")

        print("\n   CLV par segment :")
        for seg, row in clv_segment.iterrows():
            print(f"     {seg} : CLV moyen = {row['CLV_Moyen']:,.0f} FCFA, "
                  f"Nb clients = {int(row['Nb_Clients']):,}")

# ==============================================================================
# 9. DISTRIBUTION DE LA FRÉQUENCE D'ACHAT
# ==============================================================================
print("\n[9] Distribution de la fréquence d'achat...")

if not rfm.empty and 'Frequence' in rfm.columns:
    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Histogramme
    axes[0].hist(rfm['Frequence'], bins=30, color='#00BCD4', edgecolor='white', alpha=0.8)
    axes[0].axvline(x=rfm['Frequence'].mean(), color='red', linestyle='--', linewidth=2,
                    label=f'Moyenne : {rfm["Frequence"].mean():.1f}')
    axes[0].axvline(x=rfm['Frequence'].median(), color='orange', linestyle='--', linewidth=2,
                    label=f'Médiane : {rfm["Frequence"].median():.1f}')
    axes[0].set_title("Distribution de la fréquence d'achat", fontsize=12, fontweight='bold')
    axes[0].set_xlabel('Fréquence (nombre d\'achats)', fontsize=10)
    axes[0].set_ylabel('Nombre de clients', fontsize=10)
    axes[0].legend(fontsize=9)
    axes[0].grid(True, alpha=0.3)

    # Fréquence par segment
    if 'Segment_RFM' in rfm.columns:
        freq_seg = rfm.groupby('Segment_RFM')['Frequence'].mean().sort_values()
        couleurs_freq = plt.cm.viridis(np.linspace(0.2, 0.9, len(freq_seg)))
        axes[1].barh(freq_seg.index, freq_seg.values, color=couleurs_freq, edgecolor='white')
        axes[1].set_title("Fréquence d'achat moyenne par segment", fontsize=12, fontweight='bold')
        axes[1].set_xlabel('Fréquence moyenne', fontsize=10)
        for i, v in enumerate(freq_seg.values):
            axes[1].text(v + 0.1, i, f'{v:.1f}', va='center', fontsize=9)
        axes[1].grid(True, axis='x', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'frequence_achat.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : frequence_achat.png")

    print(f"   Fréquence moyenne : {rfm['Frequence'].mean():.1f} achats")
    print(f"   Fréquence médiane : {rfm['Frequence'].median():.1f} achats")

# ==============================================================================
# 10. HEATMAP DE CORRÉLATION (DIMENSIONS SATISFACTION)
# ==============================================================================
print("\n[10] Heatmap de corrélation (dimensions satisfaction)...")

if not satisfaction.empty:
    colonnes_satisfaction = [c for c in ['Score_Global', 'Score_Qualite', 'Score_Prix',
                                          'Score_Service', 'Score_Livraison'] if c in satisfaction.columns]

    if len(colonnes_satisfaction) >= 2:
        matrice_corr = satisfaction[colonnes_satisfaction].corr()

        # Renommage pour affichage
        rename_map = {
            'Score_Global': 'Global',
            'Score_Qualite': 'Qualité',
            'Score_Prix': 'Prix',
            'Score_Service': 'Service',
            'Score_Livraison': 'Livraison'
        }
        labels_corr = [rename_map.get(c, c) for c in colonnes_satisfaction]

        fig, ax = plt.subplots(figsize=(8, 6), constrained_layout=True)
        im = ax.imshow(matrice_corr.values, cmap='RdYlBu_r', vmin=-1, vmax=1)
        ax.set_xticks(range(len(labels_corr)))
        ax.set_yticks(range(len(labels_corr)))
        ax.set_xticklabels(labels_corr, rotation=45, ha='right', fontsize=10)
        ax.set_yticklabels(labels_corr, fontsize=10)
        for i in range(len(colonnes_satisfaction)):
            for j in range(len(colonnes_satisfaction)):
                ax.text(j, i, f'{matrice_corr.values[i, j]:.2f}',
                        ha='center', va='center', fontsize=10,
                        color='white' if abs(matrice_corr.values[i, j]) > 0.5 else 'black')
        cbar = fig.colorbar(im, ax=ax, shrink=0.8)
        cbar.set_label('Coefficient de corrélation', fontsize=10)
        ax.set_title("Corrélation entre dimensions de satisfaction", fontsize=13, fontweight='bold')
        fig.savefig(os.path.join(OUTPUT_DIR, 'correlation_satisfaction.png'), dpi=150)
        plt.close(fig)
        print("   Graphique sauvegardé : correlation_satisfaction.png")

# ==============================================================================
# 11. EXPORT DU RÉSUMÉ
# ==============================================================================
print("\n[11] Export du résumé client...")

resume_data = []

# Nombre de clients
if not rfm.empty:
    resume_data.append({'Indicateur': 'Nombre de clients analysés', 'Valeur': len(rfm), 'Unité': 'Clients'})

# Segments RFM
if not rfm.empty and 'Segment_RFM' in rfm.columns:
    for seg, count in rfm['Segment_RFM'].value_counts().items():
        resume_data.append({'Indicateur': f'Segment {seg}', 'Valeur': count, 'Unité': 'Clients'})

# Churn
if not scoring.empty and 'Prob_Churn' in scoring.columns:
    resume_data.append({'Indicateur': 'Probabilité de churn moyenne', 'Valeur': scoring['Prob_Churn'].mean(), 'Unité': '%'})
    resume_data.append({'Indicateur': 'Clients haut risque (>50%)', 'Valeur': (scoring['Prob_Churn'] > 50).sum(), 'Unité': 'Clients'})

# Satisfaction
if not satisfaction.empty and 'Score_Global' in satisfaction.columns:
    resume_data.append({'Indicateur': 'Score satisfaction moyen', 'Valeur': satisfaction['Score_Global'].mean(), 'Unité': '/10'})
    if 'NPS_Categorie' in satisfaction.columns:
        nps_counts = satisfaction['NPS_Categorie'].value_counts()
        for cat in ['Promoteur', 'Passif', 'Détracteur']:
            if cat in nps_counts.index:
                resume_data.append({'Indicateur': f'NPS {cat}',
                                    'Valeur': nps_counts[cat], 'Unité': 'Réponses'})

# Campagnes
if not campagnes.empty:
    resume_data.append({'Indicateur': 'Nombre de campagnes', 'Valeur': len(campagnes), 'Unité': 'Campagnes'})
    if 'ROI_Pct' in campagnes.columns:
        resume_data.append({'Indicateur': 'ROI moyen campagnes', 'Valeur': campagnes['ROI_Pct'].mean(), 'Unité': '%'})

# Retours
if not retours.empty:
    resume_data.append({'Indicateur': 'Nombre de retours', 'Valeur': len(retours), 'Unité': 'Retours'})
    if 'Montant_Remboursement' in retours.columns:
        resume_data.append({'Indicateur': 'Montant total remboursé',
                            'Valeur': retours['Montant_Remboursement'].sum(), 'Unité': 'FCFA'})

# CLV
if not rfm.empty and 'Montant_Total' in rfm.columns:
    resume_data.append({'Indicateur': 'CLV moyenne', 'Valeur': rfm['Montant_Total'].mean(), 'Unité': 'FCFA'})
    resume_data.append({'Indicateur': 'Panier moyen global', 'Valeur': rfm['Panier_Moyen'].mean(), 'Unité': 'FCFA'})

resume_df = pd.DataFrame(resume_data)
resume_path = os.path.join(OUTPUT_DIR, 'resume_analyse_clients.csv')
resume_df.to_csv(resume_path, index=False, encoding='utf-8-sig')
print(f"   Résumé exporté : {resume_path}")

# ==============================================================================
# FIN
# ==============================================================================
print("\n" + "=" * 70)
print("  Analyse Clients terminée avec succès !")
print(f"  Graphiques sauvegardés dans : {OUTPUT_DIR}")
print("=" * 70)
