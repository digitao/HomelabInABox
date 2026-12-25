# Mozilla Sync Server

<span style="color:#e64340">**! warning - no matter how hard I tried I could not get this to work... preserved here in case someone gets up the courage to try again !**</span>

If you use a mozilla based browser you can use the opensource rust syncserver from [GitHub - mozilla-services/syncstorage-rs: Sync Storage server in Rust](https://github.com/mozilla-services/syncstorage-rs) to sync your browsers accross machines, phones and tablets, without using the mozillas servers, you can do this the easy way by using docker, basically install docker on the LXC Container then folow the instructions [Run Your Own Sync-1.5 Server with Docker - Mozilla Syncstorage-rs](https://mozilla-services.github.io/syncstorage-rs/how-to/how-to-run-with-docker.html), but if you want to do something a little less 'standard' then follow the guide below (derived from [Introduction - Mozilla Syncstorage-rs](https://mozilla-services.github.io/syncstorage-rs/)) and tested.

### Prerequisites

The sync server requires a database (Postgres, MySQL or the google spanner emulator) to store its data in, my setup ongoing may need a postgres server for othe uses, so I'm going to be setting it up in a seperate container for more general use, if you are only going to use the DB only for syncserver, you can do this all in one container.

Setup a container for your postgresql server, your going to want  at least a couple of CPU cores, I gave it 4GB of RAM and a 12GB boot disk I'll update after a while once I have a better handle on the required resources, one thing to note is that you are going to want to use the database a lot storage can grow quite a lot, so maybe think about making the container priviledged and pass through some large fast storage (attach a folder from host storage) for the DB to use, this is what I did.

After the container is setup and updated (don't forget to set your locale), install the postgresql package, and start the server.

```bash
apt install postgresql
systemctl start postgres
systemctl enable postgres
```

Create the databases and login to create the accss as the postgres user.

```bash
su postgres
createdb -U postgres syncstorage
createdb -U postgres tokenserver
psql -U postgres -d syncstorage
```

you should now be at a psql prompt. so go ahead and create the user required for the syncserver to access the db, obviously edit the password to something unique. (Note: the last grant is a litlle puzzling but I found it neccesary for rusts diesel tool to do the db migrations)

```bash
psql (17.12 (Debian 17.12-0+deb13u1))
Type "help" for help.

syncstorage=# CREATE USER syncserver WITH PASSWORD '<REPLACE THIS>';
CREATE ROLE
syncstorage=# GRANT ALL PRIVILEGES ON DATABASE syncstorage TO syncserver;
GRANT
syncstorage=# GRANT ALL PRIVILEGES ON DATABASE tokenserver TO syncserver;
GRANT
syncstorage=# GRANT USAGE, CREATE ON SCHEMA public TO syncserver;
GRANT
syncstorage=# quit
```

then we have to do that last line again connected to syncstorage....

```bash
$- psql -U postgres -d syncstorage
psql (17.12 (Debian 17.12-0+deb13u1))
Type "help" for help.

syncstorage=# GRANT USAGE, CREATE ON SCHEMA public TO syncserver;
GRANT
syncstorage=# quit
```

Finally we need to edit the pg_hba.conf file found in one of the subdirectories of /etc/postgresql and add the following line, replacing the network IP of course, this will allow any host on the network with the password to access these databases.

```sh
# ----------------------------------
# Put your actual configuration here
# ----------------------------------
#
# If you want to allow non-local connections, you need to add more
# "host" records.  In that case you will also need to make PostgreSQL
# listen on a non-local interface via the listen_addresses
# configuration parameter, or via the -i or -h command line switches.

hostssl	syncstorage,tokenserver		syncserver	<YOUR NETWORK IP>/24		password
```

now your postgresql server, database and tables are set make a note of the passwd you just set and lets setup the syncserver.

### Setting Up the syncserver

```bash
apt install curl ca-certificates build-essential postgresql-client postgresql-server-dev-all
apt install git
git clone https://github.com/mozilla-services/syncstorage-rs.git
#export SYNC_TOKENSERVER__RUN_MIGRATIONS=false
#export SYNC_TOKENSERVER__DATABASE_URL=postgres://syncserver:jnaoifjoaei@hl-postgras.lan/tokenserver
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env
cargo install diesel_cli --no-default-features --features postgres
cd syncstorage-rs
diesel migration run --migration-dir=tokenserver-postgres/migrations --database-url=postgres://syncserver:<db passwd>@hl-postgres.lan/tokenserver
diesel migration run --migration-dir=syncstorage-postgres/migrations --database-url=postgres://syncserver:<db passwd>@hl-postgres.lan/syncstorage
```

Then configure and build the server itself and run....
