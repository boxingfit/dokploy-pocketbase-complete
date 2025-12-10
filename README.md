# PocketBase + Litestream + Cloudflare R2

🚀 **PocketBase production-ready** avec backup SQLite temps réel et structure de développement complète.

## 📁 Structure du projet

```
├── docker-compose.yml     # Orchestration Docker
├── Dockerfile             # Image PocketBase + Litestream
├── litestream.yml         # Config réplication R2
├── entrypoint.sh          # Script démarrage + restore
├── .env.example           # Template variables
│
├── pb_hooks/              # 🪝 Tes hooks JavaScript/Go
│   └── main.pb.js         # Exemple de hooks
│
├── pb_migrations/         # 📦 Migrations de schéma
│   └── README.md
│
└── pb_public/             # 🌐 Fichiers statiques
    └── index.html         # Page d'accueil custom
```

## 🚀 Workflow de développement

### 1. Clone et configure

```bash
git clone https://github.com/boxingfit/dokploy-pocketbase-template.git
cd dokploy-pocketbase-template
cp .env.example .env
# Édite .env avec tes credentials R2
```

### 2. Développe tes hooks

Édite `pb_hooks/main.pb.js` :

```javascript
// Exemple: endpoint API custom
routerAdd("GET", "/api/stats", (e) => {
    const users = $app.countRecords("users")
    return e.json(200, { totalUsers: users })
})

// Exemple: hook après création
onRecordAfterCreateSuccess((e) => {
    console.log("New record:", e.record.id)
}, "posts")
```

### 3. Push et déploie

```bash
git add .
git commit -m "Add custom hooks"
git push
```

Dokploy redéploie automatiquement ! 🎉

## 📦 Migrations

### Exporter depuis l'admin UI

1. Va dans **Settings** > **Export collections**
2. Télécharge le fichier
3. Place-le dans `pb_migrations/`

### Créer manuellement

```javascript
// pb_migrations/1234567890_add_posts.js
migrate((app) => {
    const collection = new Collection({
        name: "posts",
        type: "base",
        fields: [
            { name: "title", type: "text", required: true },
            { name: "content", type: "editor" },
            { name: "published", type: "bool" }
        ]
    })
    app.save(collection)
}, (app) => {
    const collection = app.findCollectionByNameOrId("posts")
    app.delete(collection)
})
```

## 🌐 Fichiers publics

Place tes assets dans `pb_public/` :

```
pb_public/
├── index.html      # Page d'accueil
├── favicon.ico
├── css/
│   └── style.css
└── js/
    └── app.js
```

Accessible à : `https://ton-domaine.com/`

## ⚙️ Configuration Dokploy

### Variables d'environnement

| Variable | Description |
|----------|-------------|
| `R2_ENDPOINT` | `https://ACCOUNT_ID.r2.cloudflarestorage.com` |
| `R2_BUCKET` | Nom du bucket |
| `R2_PATH` | Chemin dans le bucket |
| `R2_ACCESS_KEY_ID` | Clé d'accès R2 |
| `R2_SECRET_ACCESS_KEY` | Clé secrète R2 |

### Domaine

Configure le port **8090** dans Dokploy.

## 🔄 Fonctionnement Litestream

```
┌─────────────────┐     ┌─────────────────┐
│   PocketBase    │────▶│   Litestream    │
│   (SQLite)      │     │   (Replica)     │
└─────────────────┘     └────────┬────────┘
                                 │
                                 ▼ ~1s
                        ┌─────────────────┐
                        │  Cloudflare R2  │
                        │    (Backup)     │
                        └─────────────────┘
```

- **Sync toutes les secondes**
- **Restore automatique** au démarrage si pas de DB locale
- **Rétention 7 jours**

## 📚 Ressources

- [PocketBase Hooks](https://pocketbase.io/docs/js-overview/)
- [PocketBase Migrations](https://pocketbase.io/docs/js-migrations/)
- [Litestream Guide](https://litestream.io/guides/s3/)
- [Cloudflare R2](https://developers.cloudflare.com/r2/)

## 📄 License

MIT
