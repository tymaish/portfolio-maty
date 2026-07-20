#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
================================================================================
  AFRICA RETAIL GROUP - Projet 2 : Dashboard Finance
================================================================================
  Script d'analyse financière complet :
  - Tendance P&L (CA, Marge brute, EBITDA, Résultat net)
  - Comparaison Budget vs Réalisé
  - Tendance de trésorerie
  - Radar chart des ratios financiers
  - Structure des coûts
  - Tendance marge EBITDA
  - Waterfall chart P&L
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
from matplotlib.patches import FancyBboxPatch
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
print("  AFRICA RETAIL GROUP - Dashboard Finance")
print("=" * 70)

# ==============================================================================
# 1. CHARGEMENT DES DONNÉES
# ==============================================================================
print("\n[1] Chargement des données...")

fichiers = {
    'comptes': 'comptes.csv',
    'ecritures': 'ecritures_comptables.csv',
    'budget': 'budget.csv',
    'tresorerie': 'tresorerie.csv',
    'resultats': 'resultats_mensuels.csv',
    'ratios': 'ratios_financiers.csv'
}

data = {}
for key, filename in fichiers.items():
    try:
        data[key] = pd.read_csv(os.path.join(DATA_DIR, filename), encoding='utf-8-sig')
        print(f"   {filename} : {data[key].shape[0]} lignes, {data[key].shape[1]} colonnes")
    except Exception as e:
        print(f"   ERREUR lors du chargement de {filename} : {e}")
        data[key] = pd.DataFrame()

resultats = data.get('resultats', pd.DataFrame())
budget = data.get('budget', pd.DataFrame())
tresorerie = data.get('tresorerie', pd.DataFrame())
ratios = data.get('ratios', pd.DataFrame())
comptes = data.get('comptes', pd.DataFrame())
ecritures = data.get('ecritures', pd.DataFrame())

if resultats.empty:
    print("\n   ERREUR CRITIQUE : Impossible de charger les résultats mensuels. Arrêt.")
    sys.exit(1)

# ==============================================================================
# 2. PRÉPARATION DES DONNÉES
# ==============================================================================
print("\n[2] Préparation des données...")

# Conversion de la période pour les résultats
if 'Periode' in resultats.columns:
    resultats['Periode_dt'] = pd.to_datetime(resultats['Periode'], format='%Y-%m', errors='coerce')
    resultats = resultats.sort_values('Periode_dt')

if not tresorerie.empty and 'Periode' in tresorerie.columns:
    tresorerie['Periode_dt'] = pd.to_datetime(tresorerie['Periode'], format='%Y-%m', errors='coerce')
    tresorerie = tresorerie.sort_values('Periode_dt')

if not ratios.empty and 'Periode' in ratios.columns:
    ratios['Periode_dt'] = pd.to_datetime(ratios['Periode'], format='%Y-%m', errors='coerce')
    ratios = ratios.sort_values('Periode_dt')

if not budget.empty and 'Periode' in budget.columns:
    budget['Periode_dt'] = pd.to_datetime(budget['Periode'], format='%Y-%m', errors='coerce')
    budget = budget.sort_values('Periode_dt')

# Statistiques descriptives
colonnes_fin = ['Chiffre_Affaires', 'Marge_Brute', 'EBITDA', 'Resultat_Net']
colonnes_fin_existantes = [c for c in colonnes_fin if c in resultats.columns]
if colonnes_fin_existantes:
    print("\n   Statistiques descriptives (résultats mensuels) :")
    print(resultats[colonnes_fin_existantes].describe().round(0).to_string())

# ==============================================================================
# 3. TENDANCE P&L - Graphique multi-lignes
# ==============================================================================
print("\n[3] Tendance P&L (CA, Marge brute, EBITDA, Résultat net)...")

if all(c in resultats.columns for c in ['Periode', 'Chiffre_Affaires', 'Marge_Brute', 'EBITDA', 'Resultat_Net']):
    periodes = resultats['Periode'].values

    fig, ax = plt.subplots(figsize=(14, 7), constrained_layout=True)
    ax.plot(periodes, resultats['Chiffre_Affaires'].values, marker='o', linewidth=2,
            markersize=3, label="Chiffre d'affaires", color='#2196F3')
    ax.plot(periodes, resultats['Marge_Brute'].values, marker='s', linewidth=2,
            markersize=3, label='Marge brute', color='#4CAF50')
    ax.plot(periodes, resultats['EBITDA'].values, marker='^', linewidth=2,
            markersize=3, label='EBITDA', color='#FF9800')
    ax.plot(periodes, resultats['Resultat_Net'].values, marker='D', linewidth=2,
            markersize=3, label='Résultat net', color='#E91E63')

    ax.axhline(y=0, color='black', linewidth=0.8, linestyle='--')
    ax.set_title("Tendance P&L mensuel", fontsize=14, fontweight='bold')
    ax.set_xlabel('Période', fontsize=11)
    ax.set_ylabel('Montant (FCFA)', fontsize=11)
    ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
    plt.xticks(rotation=45, ha='right', fontsize=7)
    ax.legend(fontsize=10, loc='upper left')
    ax.grid(True, alpha=0.3)
    fig.savefig(os.path.join(OUTPUT_DIR, 'tendance_pl.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : tendance_pl.png")

# ==============================================================================
# 4. COMPARAISON BUDGET VS RÉALISÉ - Graphique en barres
# ==============================================================================
print("\n[4] Comparaison Budget vs Réalisé...")

if not budget.empty and all(c in budget.columns for c in ['Periode', 'Budget_Ventes', 'Realise_Ventes']):
    fig, axes = plt.subplots(2, 2, figsize=(16, 10), constrained_layout=True)

    comparaisons = [
        ('Budget_Ventes', 'Realise_Ventes', 'Ventes', '#2196F3', '#E91E63'),
        ('Budget_Achats', 'Realise_Achats', 'Achats', '#FF9800', '#9C27B0'),
        ('Budget_Personnel', 'Realise_Personnel', 'Personnel', '#4CAF50', '#F44336'),
        ('Budget_EBITDA', 'Realise_EBITDA', 'EBITDA', '#00BCD4', '#FF5722'),
    ]

    for idx, (col_b, col_r, titre, couleur_b, couleur_r) in enumerate(comparaisons):
        ax = axes[idx // 2][idx % 2]
        if col_b in budget.columns and col_r in budget.columns:
            x = np.arange(len(budget))
            largeur = 0.35
            ax.bar(x - largeur / 2, budget[col_b].values, largeur,
                   label='Budget', color=couleur_b, alpha=0.8, edgecolor='white')
            ax.bar(x + largeur / 2, budget[col_r].values, largeur,
                   label='Réalisé', color=couleur_r, alpha=0.8, edgecolor='white')
            ax.set_title(f'Budget vs Réalisé - {titre}', fontsize=11, fontweight='bold')
            ax.set_ylabel('Montant (FCFA)', fontsize=9)
            ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
            ax.set_xticks(x[::3])
            ax.set_xticklabels(budget['Periode'].values[::3], rotation=45, ha='right', fontsize=7)
            ax.legend(fontsize=8)
            ax.grid(True, axis='y', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'budget_vs_realise.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : budget_vs_realise.png")

    # Calcul des écarts
    if 'Budget_Ventes' in budget.columns and 'Realise_Ventes' in budget.columns:
        ecart_ventes = ((budget['Realise_Ventes'].sum() - budget['Budget_Ventes'].sum())
                        / budget['Budget_Ventes'].sum() * 100)
        print(f"   Écart global Ventes : {ecart_ventes:+.1f}%")
    if 'Budget_EBITDA' in budget.columns and 'Realise_EBITDA' in budget.columns:
        ecart_ebitda = ((budget['Realise_EBITDA'].sum() - budget['Budget_EBITDA'].sum())
                        / abs(budget['Budget_EBITDA'].sum()) * 100)
        print(f"   Écart global EBITDA : {ecart_ebitda:+.1f}%")

# ==============================================================================
# 5. TENDANCE DE TRÉSORERIE
# ==============================================================================
print("\n[5] Tendance de trésorerie...")

if not tresorerie.empty and 'Solde_Fin' in tresorerie.columns:
    fig, ax1 = plt.subplots(figsize=(14, 6), constrained_layout=True)

    # Solde de fin de période
    ax1.fill_between(tresorerie['Periode'].values, tresorerie['Solde_Fin'].values,
                     alpha=0.3, color='#2196F3')
    ax1.plot(tresorerie['Periode'].values, tresorerie['Solde_Fin'].values,
             marker='o', linewidth=2, color='#2196F3', markersize=4, label='Solde de fin')
    ax1.set_ylabel('Solde (FCFA)', fontsize=11, color='#2196F3')
    ax1.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))
    ax1.tick_params(axis='y', labelcolor='#2196F3')

    # Flux net sur axe secondaire
    ax2 = ax1.twinx()
    couleurs_flux = ['#4CAF50' if v >= 0 else '#F44336' for v in tresorerie['Flux_Net'].values]
    ax2.bar(tresorerie['Periode'].values, tresorerie['Flux_Net'].values,
            color=couleurs_flux, alpha=0.6, width=0.6, label='Flux net')
    ax2.set_ylabel('Flux net (FCFA)', fontsize=11, color='#666666')
    ax2.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
    ax2.tick_params(axis='y', labelcolor='#666666')

    ax1.set_title("Évolution de la trésorerie", fontsize=14, fontweight='bold')
    ax1.set_xlabel('Période', fontsize=11)
    plt.xticks(rotation=45, ha='right', fontsize=7)
    lines1, labels1 = ax1.get_legend_handles_labels()
    lines2, labels2 = ax2.get_legend_handles_labels()
    ax1.legend(lines1 + lines2, labels1 + labels2, loc='upper left', fontsize=9)
    ax1.grid(True, alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'tresorerie_tendance.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : tresorerie_tendance.png")

    # Statistiques de trésorerie
    print(f"   Solde moyen      : {tresorerie['Solde_Fin'].mean():,.0f} FCFA")
    print(f"   Solde minimum     : {tresorerie['Solde_Fin'].min():,.0f} FCFA")
    print(f"   Solde maximum     : {tresorerie['Solde_Fin'].max():,.0f} FCFA")
    print(f"   Flux net moyen    : {tresorerie['Flux_Net'].mean():,.0f} FCFA")

# ==============================================================================
# 6. RADAR CHART DES RATIOS FINANCIERS
# ==============================================================================
print("\n[6] Radar chart des ratios financiers...")

if not ratios.empty:
    colonnes_ratios = ['Ratio_Liquidite', 'ROE_Pct', 'Marge_Brute_Pct', 'Marge_Nette_Pct', 'Taux_EBITDA_Pct']
    colonnes_dispo = [c for c in colonnes_ratios if c in ratios.columns]

    if len(colonnes_dispo) >= 3:
        # Moyenne des ratios pour le radar
        moyennes = ratios[colonnes_dispo].mean()

        # Normalisation entre 0 et 1 pour le radar
        max_vals = {'Ratio_Liquidite': 20, 'ROE_Pct': 30, 'Marge_Brute_Pct': 60,
                    'Marge_Nette_Pct': 30, 'Taux_EBITDA_Pct': 40}
        valeurs_norm = []
        for col in colonnes_dispo:
            max_v = max_vals.get(col, moyennes[col] * 2 if moyennes[col] != 0 else 1)
            valeurs_norm.append(min(moyennes[col] / max_v, 1.0))

        labels_radar = {
            'Ratio_Liquidite': 'Liquidité',
            'ROE_Pct': 'ROE (%)',
            'Marge_Brute_Pct': 'Marge brute (%)',
            'Marge_Nette_Pct': 'Marge nette (%)',
            'Taux_EBITDA_Pct': 'Taux EBITDA (%)'
        }
        labels = [labels_radar.get(c, c) for c in colonnes_dispo]

        # Fermer le radar
        valeurs_norm += valeurs_norm[:1]
        angles = np.linspace(0, 2 * np.pi, len(colonnes_dispo), endpoint=False).tolist()
        angles += angles[:1]

        fig, ax = plt.subplots(figsize=(8, 8), subplot_kw=dict(polar=True), constrained_layout=True)
        ax.plot(angles, valeurs_norm, 'o-', linewidth=2, color='#2196F3', markersize=6)
        ax.fill(angles, valeurs_norm, alpha=0.25, color='#2196F3')
        ax.set_xticks(angles[:-1])
        ax.set_xticklabels(labels, fontsize=10)
        ax.set_ylim(0, 1)
        ax.set_title("Profil des ratios financiers (moyenne)", fontsize=14, fontweight='bold', pad=20)

        # Ajouter les valeurs réelles comme annotations
        for i, col in enumerate(colonnes_dispo):
            ax.annotate(f'{moyennes[col]:.1f}', xy=(angles[i], valeurs_norm[i]),
                        fontsize=8, ha='center', va='bottom', fontweight='bold', color='#1565C0')

        fig.savefig(os.path.join(OUTPUT_DIR, 'ratios_radar.png'), dpi=150)
        plt.close(fig)
        print("   Graphique sauvegardé : ratios_radar.png")

# ==============================================================================
# 7. STRUCTURE DES COÛTS
# ==============================================================================
print("\n[7] Structure des coûts...")

if all(c in resultats.columns for c in ['Cout_Marchandises', 'Charges_Personnel', 'Charges_Operationnelles', 'Amortissements', 'Charges_Financieres', 'Impot_Societe']):
    couts_totaux = {
        'Coût marchandises': resultats['Cout_Marchandises'].sum(),
        'Charges personnel': resultats['Charges_Personnel'].sum(),
        'Charges opérationnelles': resultats['Charges_Operationnelles'].sum(),
        'Amortissements': resultats['Amortissements'].sum(),
        'Charges financières': resultats['Charges_Financieres'].sum(),
        'Impôt société': resultats['Impot_Societe'].sum(),
    }

    # Supprimer les valeurs négatives ou nulles
    couts_totaux = {k: v for k, v in couts_totaux.items() if v > 0}
    labels_couts = list(couts_totaux.keys())
    valeurs_couts = list(couts_totaux.values())

    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Graphique circulaire
    couleurs_cout = plt.cm.Set3(np.linspace(0, 1, len(labels_couts)))
    wedges, texts, autotexts = axes[0].pie(
        valeurs_couts, labels=labels_couts, autopct='%1.1f%%',
        colors=couleurs_cout, startangle=90, textprops={'fontsize': 9}
    )
    for autotext in autotexts:
        autotext.set_fontsize(8)
        autotext.set_fontweight('bold')
    axes[0].set_title("Structure des coûts", fontsize=12, fontweight='bold')

    # Barres horizontales
    y_pos = range(len(labels_couts))
    axes[1].barh(y_pos, valeurs_couts, color=couleurs_cout, edgecolor='white')
    axes[1].set_yticks(y_pos)
    axes[1].set_yticklabels(labels_couts, fontsize=9)
    axes[1].set_title("Coûts totaux par poste", fontsize=12, fontweight='bold')
    axes[1].set_xlabel('Montant (FCFA)', fontsize=10)
    axes[1].xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))
    for i, v in enumerate(valeurs_couts):
        axes[1].text(v * 1.01, i, f'{v/1e9:.2f} Md', va='center', fontsize=8)
    axes[1].grid(True, axis='x', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'structure_couts.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : structure_couts.png")

# ==============================================================================
# 8. TENDANCE MARGE EBITDA MENSUELLE
# ==============================================================================
print("\n[8] Tendance marge EBITDA mensuelle...")

if 'Taux_EBITDA_Pct' in resultats.columns:
    fig, ax1 = plt.subplots(figsize=(14, 6), constrained_layout=True)

    ax1.bar(resultats['Periode'].values, resultats['EBITDA'].values,
            color=['#4CAF50' if v >= 0 else '#F44336' for v in resultats['EBITDA'].values],
            alpha=0.6, label='EBITDA (FCFA)')
    ax1.set_ylabel('EBITDA (FCFA)', fontsize=11, color='#2196F3')
    ax1.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))

    ax2 = ax1.twinx()
    ax2.plot(resultats['Periode'].values, resultats['Taux_EBITDA_Pct'].values,
             marker='o', linewidth=2.5, color='#FF9800', markersize=5, label='Taux EBITDA (%)')
    ax2.axhline(y=0, color='black', linewidth=0.8, linestyle='--')
    ax2.set_ylabel('Taux EBITDA (%)', fontsize=11, color='#FF9800')
    ax2.tick_params(axis='y', labelcolor='#FF9800')

    ax1.set_title("EBITDA et marge EBITDA mensuelle", fontsize=14, fontweight='bold')
    ax1.set_xlabel('Période', fontsize=11)
    plt.xticks(rotation=45, ha='right', fontsize=7)
    lines1, labels1 = ax1.get_legend_handles_labels()
    lines2, labels2 = ax2.get_legend_handles_labels()
    ax1.legend(lines1 + lines2, labels1 + labels2, loc='upper left', fontsize=9)
    ax1.grid(True, alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'marge_ebitda.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : marge_ebitda.png")

    print(f"   Taux EBITDA moyen : {resultats['Taux_EBITDA_Pct'].mean():.1f}%")
    print(f"   Taux EBITDA min   : {resultats['Taux_EBITDA_Pct'].min():.1f}%")
    print(f"   Taux EBITDA max   : {resultats['Taux_EBITDA_Pct'].max():.1f}%")

# ==============================================================================
# 9. WATERFALL CHART P&L
# ==============================================================================
print("\n[9] Waterfall chart P&L...")

if all(c in resultats.columns for c in ['Chiffre_Affaires', 'Cout_Marchandises', 'Charges_Personnel',
                                          'Charges_Operationnelles', 'Amortissements', 'Charges_Financieres',
                                          'Impot_Societe', 'Resultat_Net']):
    # Agrégation annuelle
    if 'Annee' in resultats.columns:
        pl_annuel = resultats.groupby('Annee').agg({
            'Chiffre_Affaires': 'sum',
            'Cout_Marchandises': 'sum',
            'Marge_Brute': 'sum',
            'Charges_Personnel': 'sum',
            'Charges_Operationnelles': 'sum',
            'EBITDA': 'sum',
            'Amortissements': 'sum',
            'Charges_Financieres': 'sum',
            'Resultat_Net': 'sum'
        }).reset_index()

        annees = pl_annuel['Annee'].unique()

        for annee in annees:
            data_annee = pl_annuel[pl_annuel['Annee'] == annee].iloc[0]

            # Étapes du waterfall
            etapes = ['CA', 'Coût march.', 'Marge brute', 'Ch. personnel',
                      'Ch. opérat.', 'EBITDA', 'Amortisst.', 'Ch. financ.', 'Rés. net']
            valeurs = [
                data_annee['Chiffre_Affaires'],
                -data_annee['Cout_Marchandises'],
                data_annee['Marge_Brute'],
                -data_annee['Charges_Personnel'],
                -data_annee['Charges_Operationnelles'],
                data_annee['EBITDA'],
                -data_annee['Amortissements'],
                -data_annee['Charges_Financieres'],
                data_annee['Resultat_Net']
            ]

            # Calcul des positions cumulées pour le waterfall
            cumul = 0
            bottoms = []
            bar_heights = []
            colors = []

            for i, (etape, val) in enumerate(zip(etapes, valeurs)):
                if etape in ['CA', 'Marge brute', 'EBITDA', 'Rés. net']:
                    # Sous-totaux : barre depuis le cumul actuel
                    bottoms.append(0 if i == 0 else cumul)
                    bar_heights.append(val if i == 0 else val - cumul + (valeurs[i-1] if valeurs[i-1] < 0 else 0))
                    colors.append('#2196F3' if etape == 'CA' else '#4CAF50' if etape == 'Marge brute'
                                  else '#FF9800' if etape == 'EBITDA' else '#9C27B0')
                    cumul = val
                else:
                    # Étapes intermédiaires
                    if val < 0:
                        bottoms.append(cumul + val)
                        bar_heights.append(abs(val))
                        colors.append('#F44336')
                        cumul += val
                    else:
                        bottoms.append(cumul)
                        bar_heights.append(val)
                        colors.append('#4CAF50')
                        cumul += val

            fig, ax = plt.subplots(figsize=(14, 7), constrained_layout=True)
            ax.bar(etapes, bar_heights, bottom=bottoms, color=colors, edgecolor='white', width=0.6)

            # Lignes de connexion
            for i in range(len(etapes) - 1):
                ax.plot([i + 0.3, i + 0.7], [bottoms[i] + bar_heights[i], bottoms[i] + bar_heights[i]],
                        color='gray', linewidth=0.8, linestyle='--')

            # Annotations
            for i, (etape, val) in enumerate(zip(etapes, valeurs)):
                y_pos = bottoms[i] + bar_heights[i] / 2
                if abs(val) >= 1e9:
                    texte = f'{val/1e9:.1f} Md'
                else:
                    texte = f'{val/1e6:.0f} M'
                ax.text(i, bottoms[i] + bar_heights[i] + abs(bar_heights[i]) * 0.05,
                        texte, ha='center', fontsize=8, fontweight='bold')

            ax.axhline(y=0, color='black', linewidth=0.8)
            ax.set_title(f"Waterfall P&L - {annee}", fontsize=14, fontweight='bold')
            ax.set_ylabel('Montant (FCFA)', fontsize=11)
            ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))
            ax.grid(True, axis='y', alpha=0.3)

            fig.savefig(os.path.join(OUTPUT_DIR, f'waterfall_pl_{annee}.png'), dpi=150)
            plt.close(fig)
            print(f"   Graphique sauvegardé : waterfall_pl_{annee}.png")

# ==============================================================================
# 10. EXPORT DU RÉSUMÉ
# ==============================================================================
print("\n[10] Export du résumé financier...")

resume_data = []

if not resultats.empty:
    ca_total = resultats['Chiffre_Affaires'].sum() if 'Chiffre_Affaires' in resultats.columns else 0
    resume_data.append({'Indicateur': 'CA total', 'Valeur': ca_total, 'Unité': 'FCFA'})

    if 'Resultat_Net' in resultats.columns:
        rn_total = resultats['Resultat_Net'].sum()
        resume_data.append({'Indicateur': 'Résultat net total', 'Valeur': rn_total, 'Unité': 'FCFA'})
        if ca_total > 0:
            resume_data.append({'Indicateur': 'Marge nette globale', 'Valeur': rn_total / ca_total * 100, 'Unité': '%'})

    if 'EBITDA' in resultats.columns:
        ebitda_total = resultats['EBITDA'].sum()
        resume_data.append({'Indicateur': 'EBITDA total', 'Valeur': ebitda_total, 'Unité': 'FCFA'})
        if ca_total > 0:
            resume_data.append({'Indicateur': 'Taux EBITDA global', 'Valeur': ebitda_total / ca_total * 100, 'Unité': '%'})

    if 'Marge_Brute' in resultats.columns:
        mb_total = resultats['Marge_Brute'].sum()
        resume_data.append({'Indicateur': 'Marge brute totale', 'Valeur': mb_total, 'Unité': 'FCFA'})
        if ca_total > 0:
            resume_data.append({'Indicateur': 'Taux de marge brute', 'Valeur': mb_total / ca_total * 100, 'Unité': '%'})

if not tresorerie.empty:
    if 'Solde_Fin' in tresorerie.columns:
        resume_data.append({'Indicateur': 'Solde trésorerie (dernier mois)',
                            'Valeur': tresorerie['Solde_Fin'].iloc[-1], 'Unité': 'FCFA'})

if not ratios.empty:
    for col in ['Ratio_Liquidite', 'ROE_Pct', 'Rotation_Stocks_Jours', 'Delai_Client_Jours']:
        if col in ratios.columns:
            resume_data.append({'Indicateur': f'{col} (moyenne)',
                                'Valeur': ratios[col].mean(), 'Unité': ''})

# Par année
if 'Annee' in resultats.columns:
    for annee in resultats['Annee'].unique():
        data_an = resultats[resultats['Annee'] == annee]
        if 'Chiffre_Affaires' in data_an.columns:
            resume_data.append({'Indicateur': f'CA {annee}', 'Valeur': data_an['Chiffre_Affaires'].sum(), 'Unité': 'FCFA'})
        if 'Resultat_Net' in data_an.columns:
            resume_data.append({'Indicateur': f'Résultat net {annee}', 'Valeur': data_an['Resultat_Net'].sum(), 'Unité': 'FCFA'})

resume_df = pd.DataFrame(resume_data)
resume_path = os.path.join(OUTPUT_DIR, 'resume_analyse_finance.csv')
resume_df.to_csv(resume_path, index=False, encoding='utf-8-sig')
print(f"   Résumé exporté : {resume_path}")

# ==============================================================================
# FIN
# ==============================================================================
print("\n" + "=" * 70)
print("  Dashboard Finance terminé avec succès !")
print(f"  Graphiques sauvegardés dans : {OUTPUT_DIR}")
print("=" * 70)
