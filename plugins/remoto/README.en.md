Browse servers from the sidebar and edit their files as if they were yours: they upload themselves when you save.

- **SFTP** with a password or a private key. The computers in your `~/.ssh/config` show up too.
- **FTP** and **FTPS**.
- **S3**: Amazon, MinIO, Cloudflare R2, Backblaze… With temporary links to share.
- **.** refreshes the folder and **..** goes up one. Right-click to view just one folder or go to a path.
- Upload and download whole folders, create, rename, delete and change permissions.
- Over SSH: **Follow live** a log (`tail -f`) or run a command and see its output.
- **weterm:** if you use it, connect it once and your sessions show up here, with their folders and colors. Their files open and are edited in WetNotes. weterm connects behind the scenes: passwords never leave it.

Passwords go to the Windows credential store. Before sending yours to a new server, you're shown its fingerprint. If someone changed the file while you were editing it, you're told before uploading it.
