#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
================================================================================
  AFRICA RETAIL GROUP - Projet 1 : Analyse des Ventes
================================================================================
  Script d'analyse complet des données de vente :
  - Chargement et nettoyage des données
  - Statistiques descriptives
  - Chiffre d'affaires par mois/année, catégorie, pays, canal
  - Top produits et clients
  - Tendance mensuelle avec moyenne mobile
  - Analyse des remises
  - Ventes par segment
  - Analyse de corrélation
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
OUTPUT_DIR = SCRIPT_DIR  # Les graphiques sont sauvegardés dans le dossier du script

os.makedirs(OUTPUT_DIR, exist_ok=True)

print("=" * 70)
print("  AFRICA RETAIL GROUP - Analyse des Ventes")
print("=" * 70)

# ==============================================================================
# 1. CHARGEMENT DES DONNÉES
# ==============================================================================
print("\n[1] Chargement des données...")

try:
    produits = pd.read_csv(os.path.join(DATA_DIR, 'produits.csv'), encoding='utf-8-sig')
    print(f"   produits.csv : {produits.shape[0]} lignes, {produits.shape[1]} colonnes")
except Exception as e:
    print(f"   ERREUR lors du chargement de produits.csv : {e}")
    produits = pd.DataFrame()

try:
    clients = pd.read_csv(os.path.join(DATA_DIR, 'clients.csv'), encoding='utf-8-sig')
    print(f"   clients.csv  : {clients.shape[0]} lignes, {clients.shape[1]} colonnes")
except Exception as e:
    print(f"   ERREUR lors du chargement de clients.csv : {e}")
    clients = pd.DataFrame()

try:
    ventes = pd.read_csv(os.path.join(DATA_DIR, 'ventes.csv'), encoding='utf-8-sig')
    print(f"   ventes.csv   : {ventes.shape[0]} lignes, {ventes.shape[1]} colonnes")
except Exception as e:
    print(f"   ERREUR lors du chargement de ventes.csv : {e}")
    ventes = pd.DataFrame()

if ventes.empty:
    print("\n   ERREUR CRITIQUE : Impossible de charger les ventes. Arrêt du script.")
    sys.exit(1)

# ==============================================================================
# 2. NETTOYAGE DES DONNÉES
# ==============================================================================
print("\n[2] Nettoyage des données...")

# Vérification des valeurs manquantes
for nom, df in [('Produits', produits), ('Clients', clients), ('Ventes', ventes)]:
    if df.empty:
        continue
    null_count = df.isnull().sum().sum()
    dup_count = df.duplicated().sum()
    print(f"   {nom} : {null_count} valeurs manquantes, {dup_count} doublons")

# Conversion des dates
if 'Date_Vente' in ventes.columns:
    ventes['Date_Vente'] = pd.to_datetime(ventes['Date_Vente'], errors='coerce')
    ventes['Annee'] = ventes['Date_Vente'].dt.year
    ventes['Mois'] = ventes['Date_Vente'].dt.month
    ventes['Annee_Mois'] = ventes['Date_Vente'].dt.to_period('M')

if not clients.empty and 'Date_Inscription' in clients.columns:
    clients['Date_Inscription'] = pd.to_datetime(clients['Date_Inscription'], errors='coerce')

# Vérification des types
print("\n   Types de données (Ventes) :")
for col in ventes.columns:
    print(f"     {col} : {ventes[col].dtype}")

# ==============================================================================
# 3. STATISTIQUES DESCRIPTIVES
# ==============================================================================
print("\n[3] Statistiques descriptives...")

colonnes_numeriques = ['Quantite', 'Prix_Unitaire', 'Remise_Pct', 'Prix_Vente', 'Montant_Total']
colonnes_existantes = [c for c in colonnes_numeriques if c in ventes.columns]
if colonnes_existantes:
    print(ventes[colonnes_existantes].describe().round(2).to_string())

# ==============================================================================
# 4. CHIFFRE D'AFFAIRES PAR MOIS / ANNÉE - Graphique en ligne
# ==============================================================================
print("\n[4] Chiffre d'affaires par mois/année...")

if 'Annee_Mois' in ventes.columns and 'Montant_Total' in ventes.columns:
    ca_mensuel = ventes.groupby('Annee_Mois')['Montant_Total'].sum().sort_index()
    ca_mensuel.index = ca_mensuel.index.astype(str)

    fig, ax = plt.subplots(figsize=(14, 6), constrained_layout=True)
    ax.plot(ca_mensuel.index, ca_mensuel.values, marker='o', linewidth=2, color='#2196F3', markersize=4)
    ax.set_title("Chiffre d'affaires mensuel", fontsize=14, fontweight='bold')
    ax.set_xlabel('Période', fontsize=11)
    ax.set_ylabel("Chiffre d'affaires (FCFA)", fontsize=11)
    ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
    plt.xticks(rotation=45, ha='right', fontsize=7)
    ax.grid(True, alpha=0.3)
    fig.savefig(os.path.join(OUTPUT_DIR, 'ca_mensuel.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : ca_mensuel.png")

    # CA par année
    if 'Annee' in ventes.columns:
        ca_annuel = ventes.groupby('Annee')['Montant_Total'].sum()
        print("\n   CA par année :")
        for annee, ca in ca_annuel.items():
            print(f"     {annee} : {ca:,.0f} FCFA")

# ==============================================================================
# 5. CA PAR CATÉGORIE - Graphique en barres
# ==============================================================================
print("\n[5] Chiffre d'affaires par catégorie...")

if not produits.empty and 'ID_Produit' in ventes.columns and 'Categorie' in produits.columns:
    ventes_cat = ventes.merge(produits[['ID_Produit', 'Categorie']], on='ID_Produit', how='left')
    ca_categorie = ventes_cat.groupby('Categorie')['Montant_Total'].sum().sort_values(ascending=True)

    fig, ax = plt.subplots(figsize=(10, 6), constrained_layout=True)
    couleurs = ['#2196F3', '#4CAF50', '#FF9800', '#E91E63', '#9C27B0', '#00BCD4']
    bars = ax.barh(ca_categorie.index, ca_categorie.values,
                   color=couleurs[:len(ca_categorie)], edgecolor='white')
    ax.set_title("Chiffre d'affaires par catégorie de produit", fontsize=14, fontweight='bold')
    ax.set_xlabel("Chiffre d'affaires (FCFA)", fontsize=11)
    ax.xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))
    for bar in bars:
        width = bar.get_width()
        ax.text(width * 1.01, bar.get_y() + bar.get_height() / 2,
                f'{width/1e9:.2f} Md', va='center', fontsize=9)
    ax.grid(True, axis='x', alpha=0.3)
    fig.savefig(os.path.join(OUTPUT_DIR, 'ca_categorie.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : ca_categorie.png")

# ==============================================================================
# 6. CA PAR PAYS - Graphique en barres
# ==============================================================================
print("\n[6] Chiffre d'affaires par pays...")

if 'Pays' in ventes.columns:
    ca_pays = ventes.groupby('Pays')['Montant_Total'].sum().sort_values(ascending=True)

    fig, ax = plt.subplots(figsize=(10, 6), constrained_layout=True)
    couleurs_pays = plt.cm.Set2(np.linspace(0, 1, len(ca_pays)))
    bars = ax.barh(ca_pays.index, ca_pays.values, color=couleurs_pays, edgecolor='white')
    ax.set_title("Chiffre d'affaires par pays", fontsize=14, fontweight='bold')
    ax.set_xlabel("Chiffre d'affaires (FCFA)", fontsize=11)
    ax.xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))
    for bar in bars:
        width = bar.get_width()
        ax.text(width * 1.01, bar.get_y() + bar.get_height() / 2,
                f'{width/1e9:.2f} Md', va='center', fontsize=9)
    ax.grid(True, axis='x', alpha=0.3)
    fig.savefig(os.path.join(OUTPUT_DIR, 'ca_pays.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : ca_pays.png")

# ==============================================================================
# 7. CA PAR CANAL - Graphique circulaire
# ==============================================================================
print("\n[7] Chiffre d'affaires par canal de vente...")

if 'Canal' in ventes.columns:
    ca_canal = ventes.groupby('Canal')['Montant_Total'].sum().sort_values(ascending=False)

    fig, ax = plt.subplots(figsize=(8, 8), constrained_layout=True)
    couleurs_canal = ['#2196F3', '#4CAF50', '#FF9800', '#E91E63', '#9C27B0']
    wedges, texts, autotexts = ax.pie(
        ca_canal.values, labels=ca_canal.index, autopct='%1.1f%%',
        colors=couleurs_canal[:len(ca_canal)], startangle=90,
        textprops={'fontsize': 11}
    )
    for autotext in autotexts:
        autotext.set_fontsize(10)
        autotext.set_fontweight('bold')
    ax.set_title("Répartition du CA par canal de vente", fontsize=14, fontweight='bold')
    fig.savefig(os.path.join(OUTPUT_DIR, 'ca_canal.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : ca_canal.png")

# ==============================================================================
# 8. TOP 10 PRODUITS PAR CHIFFRE D'AFFAIRES
# ==============================================================================
print("\n[8] Top 10 produits par chiffre d'affaires...")

if 'ID_Produit' in ventes.columns:
    top_produits = ventes.groupby('ID_Produit')['Montant_Total'].sum().sort_values(ascending=False).head(10)
    # Ajout des noms de produits si disponibles
    if not produits.empty and 'Nom_Produit' in produits.columns:
        top_produits_df = top_produits.reset_index()
        top_produits_df = top_produits_df.merge(
            produits[['ID_Produit', 'Nom_Produit']], on='ID_Produit', how='left'
        )
        labels = top_produits_df['Nom_Produit'].fillna(top_produits_df['ID_Produit'])
    else:
        labels = top_produits.index

    fig, ax = plt.subplots(figsize=(12, 6), constrained_layout=True)
    bars = ax.bar(range(len(top_produits)), top_produits.values,
                  color='#2196F3', edgecolor='white')
    ax.set_xticks(range(len(top_produits)))
    ax.set_xticklabels(labels, rotation=45, ha='right', fontsize=8)
    ax.set_title("Top 10 produits par chiffre d'affaires", fontsize=14, fontweight='bold')
    ax.set_ylabel("Chiffre d'affaires (FCFA)", fontsize=11)
    ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
    for bar in bars:
        height = bar.get_height()
        ax.text(bar.get_x() + bar.get_width() / 2, height * 1.01,
                f'{height/1e6:.1f}M', ha='center', fontsize=8)
    ax.grid(True, axis='y', alpha=0.3)
    fig.savefig(os.path.join(OUTPUT_DIR, 'top10_produits.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : top10_produits.png")

    print("\n   Top 10 produits :")
    for i, (id_prod, ca) in enumerate(top_produits.items(), 1):
        nom = labels.iloc[i - 1] if hasattr(labels, 'iloc') else labels[i - 1]
        print(f"     {i}. {nom} : {ca:,.0f} FCFA")

# ==============================================================================
# 9. TOP 10 CLIENTS PAR CHIFFRE D'AFFAIRES
# ==============================================================================
print("\n[9] Top 10 clients par chiffre d'affaires...")

if 'ID_Client' in ventes.columns:
    top_clients = ventes.groupby('ID_Client')['Montant_Total'].sum().sort_values(ascending=False).head(10)
    # Ajout des noms de clients si disponibles
    if not clients.empty and 'ID_Client' in clients.columns:
        top_clients_df = top_clients.reset_index()
        top_clients_df = top_clients_df.merge(
            clients[['ID_Client', 'Prenom', 'Nom']], on='ID_Client', how='left'
        )
        labels_c = (top_clients_df['Prenom'].fillna('') + ' ' + top_clients_df['Nom'].fillna('')).str.strip()
        labels_c = labels_c.where(labels_c != '', top_clients_df['ID_Client'])
    else:
        labels_c = top_clients.index

    fig, ax = plt.subplots(figsize=(12, 6), constrained_layout=True)
    bars = ax.bar(range(len(top_clients)), top_clients.values,
                  color='#4CAF50', edgecolor='white')
    ax.set_xticks(range(len(top_clients)))
    ax.set_xticklabels(labels_c if hasattr(labels_c, 'tolist') else list(labels_c),
                       rotation=45, ha='right', fontsize=9)
    ax.set_title("Top 10 clients par chiffre d'affaires", fontsize=14, fontweight='bold')
    ax.set_ylabel("Chiffre d'affaires (FCFA)", fontsize=11)
    ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
    for bar in bars:
        height = bar.get_height()
        ax.text(bar.get_x() + bar.get_width() / 2, height * 1.01,
                f'{height/1e6:.1f}M', ha='center', fontsize=8)
    ax.grid(True, axis='y', alpha=0.3)
    fig.savefig(os.path.join(OUTPUT_DIR, 'top10_clients.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : top10_clients.png")

# ==============================================================================
# 10. TENDANCE MENSUELLE AVEC MOYENNE MOBILE
# ==============================================================================
print("\n[10] Tendance mensuelle avec moyenne mobile...")

if 'Annee_Mois' in ventes.columns and 'Montant_Total' in ventes.columns:
    ca_mensuel_serie = ventes.groupby('Annee_Mois')['Montant_Total'].sum().sort_index()
    ca_mensuel_df = ca_mensuel_serie.reset_index()
    ca_mensuel_df['Annee_Mois_str'] = ca_mensuel_df['Annee_Mois'].astype(str)

    # Moyenne mobile sur 3 mois
    ca_mensuel_df['MA_3'] = ca_mensuel_df['Montant_Total'].rolling(window=3, center=True).mean()
    # Moyenne mobile sur 6 mois
    ca_mensuel_df['MA_6'] = ca_mensuel_df['Montant_Total'].rolling(window=6, center=True).mean()

    fig, ax = plt.subplots(figsize=(14, 6), constrained_layout=True)
    ax.plot(ca_mensuel_df['Annee_Mois_str'], ca_mensuel_df['Montant_Total'],
            marker='o', linewidth=1.5, color='#2196F3', markersize=3, label='CA mensuel', alpha=0.7)
    ax.plot(ca_mensuel_df['Annee_Mois_str'], ca_mensuel_df['MA_3'],
            linewidth=2.5, color='#FF9800', label='Moyenne mobile (3 mois)')
    ax.plot(ca_mensuel_df['Annee_Mois_str'], ca_mensuel_df['MA_6'],
            linewidth=2.5, color='#E91E63', label='Moyenne mobile (6 mois)')
    ax.set_title("Tendance mensuelle du CA avec moyennes mobiles", fontsize=14, fontweight='bold')
    ax.set_xlabel('Période', fontsize=11)
    ax.set_ylabel("Chiffre d'affaires (FCFA)", fontsize=11)
    ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e6:.0f}M'))
    plt.xticks(rotation=45, ha='right', fontsize=7)
    ax.legend(fontsize=10)
    ax.grid(True, alpha=0.3)
    fig.savefig(os.path.join(OUTPUT_DIR, 'tendance_mensuelle_ma.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : tendance_mensuelle_ma.png")

# ==============================================================================
# 11. ANALYSE DES REMISES
# ==============================================================================
print("\n[11] Analyse des remises...")

if 'Remise_Pct' in ventes.columns and 'Montant_Total' in ventes.columns:
    ventes_avec_remise = ventes[ventes['Remise_Pct'] > 0]
    ventes_sans_remise = ventes[ventes['Remise_Pct'] == 0]

    pct_avec_remise = len(ventes_avec_remise) / len(ventes) * 100 if len(ventes) > 0 else 0
    remise_moyenne = ventes_avec_remise['Remise_Pct'].mean() if len(ventes_avec_remise) > 0 else 0
    ca_perdu = (ventes['Prix_Unitaire'] * ventes['Quantite'] - ventes['Montant_Total']).sum()

    print(f"   Ventes avec remise    : {len(ventes_avec_remise):,} ({pct_avec_remise:.1f}%)")
    print(f"   Ventes sans remise    : {len(ventes_sans_remise):,} ({100 - pct_avec_remise:.1f}%)")
    print(f"   Remise moyenne        : {remise_moyenne:.2f}%")
    print(f"   CA 'perdu' en remises : {ca_perdu:,.0f} FCFA")

    # Distribution des remises
    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # Histogramme des remises
    axes[0].hist(ventes_avec_remise['Remise_Pct'], bins=30, color='#FF9800', edgecolor='white', alpha=0.8)
    axes[0].set_title("Distribution des remises", fontsize=12, fontweight='bold')
    axes[0].set_xlabel('Remise (%)', fontsize=10)
    axes[0].set_ylabel('Nombre de ventes', fontsize=10)
    axes[0].grid(True, alpha=0.3)

    # CA par tranche de remise
    bins_remise = [0, 5, 10, 15, 20, 25, 30, 100]
    labels_remise = ['0-5%', '5-10%', '10-15%', '15-20%', '20-25%', '25-30%', '30%+']
    ventes['Tranche_Remise'] = pd.cut(ventes['Remise_Pct'], bins=bins_remise, labels=labels_remise, right=False)
    ca_par_remise = ventes.groupby('Tranche_Remise', observed=True)['Montant_Total'].sum()
    axes[1].bar(ca_par_remise.index.astype(str), ca_par_remise.values, color='#E91E63', edgecolor='white')
    axes[1].set_title("CA par tranche de remise", fontsize=12, fontweight='bold')
    axes[1].set_xlabel('Tranche de remise', fontsize=10)
    axes[1].set_ylabel("CA (FCFA)", fontsize=10)
    axes[1].yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))
    axes[1].tick_params(axis='x', rotation=45)
    axes[1].grid(True, axis='y', alpha=0.3)

    fig.savefig(os.path.join(OUTPUT_DIR, 'analyse_remises.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : analyse_remises.png")

# ==============================================================================
# 12. VENTES PAR SEGMENT CLIENT
# ==============================================================================
print("\n[12] Ventes par segment client...")

if not clients.empty and 'ID_Client' in ventes.columns and 'Segment' in clients.columns:
    ventes_seg = ventes.merge(clients[['ID_Client', 'Segment']], on='ID_Client', how='left')
    ca_segment = ventes_seg.groupby('Segment')['Montant_Total'].sum().sort_values(ascending=False)

    fig, axes = plt.subplots(1, 2, figsize=(14, 6), constrained_layout=True)

    # CA par segment
    couleurs_seg = ['#2196F3', '#4CAF50', '#FF9800', '#9C27B0', '#00BCD4']
    bars = axes[0].bar(ca_segment.index, ca_segment.values,
                       color=couleurs_seg[:len(ca_segment)], edgecolor='white')
    axes[0].set_title("CA par segment client", fontsize=12, fontweight='bold')
    axes[0].set_ylabel("CA (FCFA)", fontsize=10)
    axes[0].yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'{x/1e9:.1f}Md'))
    for bar in bars:
        height = bar.get_height()
        axes[0].text(bar.get_x() + bar.get_width() / 2, height * 1.01,
                     f'{height/1e9:.2f}Md', ha='center', fontsize=8)
    axes[0].grid(True, axis='y', alpha=0.3)

    # Nombre de clients par segment
    nb_clients_seg = clients['Segment'].value_counts()
    axes[1].pie(nb_clients_seg.values, labels=nb_clients_seg.index, autopct='%1.1f%%',
                colors=couleurs_seg[:len(nb_clients_seg)], startangle=90)
    axes[1].set_title("Répartition des clients par segment", fontsize=12, fontweight='bold')

    fig.savefig(os.path.join(OUTPUT_DIR, 'ventes_segment.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : ventes_segment.png")

# ==============================================================================
# 13. ANALYSE DE CORRÉLATION
# ==============================================================================
print("\n[13] Analyse de corrélation...")

colonnes_corr = [c for c in ['Quantite', 'Prix_Unitaire', 'Remise_Pct', 'Prix_Vente', 'Montant_Total'] if c in ventes.columns]
if len(colonnes_corr) >= 2:
    matrice_corr = ventes[colonnes_corr].corr()

    fig, ax = plt.subplots(figsize=(8, 6), constrained_layout=True)
    im = ax.imshow(matrice_corr.values, cmap='RdYlBu_r', vmin=-1, vmax=1)
    ax.set_xticks(range(len(colonnes_corr)))
    ax.set_yticks(range(len(colonnes_corr)))
    ax.set_xticklabels(colonnes_corr, rotation=45, ha='right', fontsize=9)
    ax.set_yticklabels(colonnes_corr, fontsize=9)
    for i in range(len(colonnes_corr)):
        for j in range(len(colonnes_corr)):
            ax.text(j, i, f'{matrice_corr.values[i, j]:.2f}',
                    ha='center', va='center', fontsize=9,
                    color='white' if abs(matrice_corr.values[i, j]) > 0.5 else 'black')
    cbar = fig.colorbar(im, ax=ax, shrink=0.8)
    cbar.set_label('Coefficient de corrélation', fontsize=10)
    ax.set_title("Matrice de corrélation des variables de vente", fontsize=13, fontweight='bold')
    fig.savefig(os.path.join(OUTPUT_DIR, 'correlation_ventes.png'), dpi=150)
    plt.close(fig)
    print("   Graphique sauvegardé : correlation_ventes.png")

# ==============================================================================
# 14. EXPORT DU RÉSUMÉ
# ==============================================================================
print("\n[14] Export du résumé d'analyse...")

resume_data = []

# CA total
if 'Montant_Total' in ventes.columns:
    ca_total = ventes['Montant_Total'].sum()
    resume_data.append({'Indicateur': 'CA Total', 'Valeur': ca_total, 'Unité': 'FCFA'})
    resume_data.append({'Indicateur': 'Nombre total de ventes', 'Valeur': len(ventes), 'Unité': 'Ventes'})
    resume_data.append({'Indicateur': 'Panier moyen', 'Valeur': ventes['Montant_Total'].mean(), 'Unité': 'FCFA'})
    resume_data.append({'Indicateur': 'Quantité totale vendue', 'Valeur': ventes['Quantite'].sum(), 'Unité': 'Unités'})

# CA par année
if 'Annee' in ventes.columns:
    for annee, ca in ventes.groupby('Annee')['Montant_Total'].sum().items():
        resume_data.append({'Indicateur': f'CA {annee}', 'Valeur': ca, 'Unité': 'FCFA'})

# CA par pays
if 'Pays' in ventes.columns:
    for pays, ca in ventes.groupby('Pays')['Montant_Total'].sum().sort_values(ascending=False).items():
        resume_data.append({'Indicateur': f'CA {pays}', 'Valeur': ca, 'Unité': 'FCFA'})

# CA par canal
if 'Canal' in ventes.columns:
    for canal, ca in ventes.groupby('Canal')['Montant_Total'].sum().sort_values(ascending=False).items():
        resume_data.append({'Indicateur': f'CA {canal}', 'Valeur': ca, 'Unité': 'FCFA'})

# Remise moyenne
if 'Remise_Pct' in ventes.columns:
    resume_data.append({'Indicateur': 'Remise moyenne', 'Valeur': ventes['Remise_Pct'].mean(), 'Unité': '%'})

# Nombre de clients
if not clients.empty:
    resume_data.append({'Indicateur': 'Nombre de clients', 'Valeur': len(clients), 'Unité': 'Clients'})

# Nombre de produits
if not produits.empty:
    resume_data.append({'Indicateur': 'Nombre de produits', 'Valeur': len(produits), 'Unité': 'Produits'})

resume_df = pd.DataFrame(resume_data)
resume_path = os.path.join(OUTPUT_DIR, 'resume_analyse_ventes.csv')
resume_df.to_csv(resume_path, index=False, encoding='utf-8-sig')
print(f"   Résumé exporté : {resume_path}")

# ==============================================================================
# FIN
# ==============================================================================
print("\n" + "=" * 70)
print("  Analyse des ventes terminée avec succès !")
print(f"  Graphiques sauvegardés dans : {OUTPUT_DIR}")
print("=" * 70)
