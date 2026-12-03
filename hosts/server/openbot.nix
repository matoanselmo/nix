# OpenBot agent server, as the official Docker image
# (https://github.com/nightly-labs/openbot/blob/main/docs/docker.md).
# It only connects out (account server, providers, TURN), so no ports are
# published. Sign in once with: sudo docker exec -it openbot openbot login
{ ... }:
{
  virtualisation.docker.enable = true;
  virtualisation.oci-containers.backend = "docker";

  virtualisation.oci-containers.containers.openbot = {
    # Pinned: upgrades migrate the database and can't be rolled back. To
    # upgrade, bump this and refetch openbot-seccomp.json from the same tag.
    image = "ghcr.io/nightly-labs/openbot:0.83.0";
    # Everything lives in /data (database, keyring, provider sign-ins).
    volumes = [ "openbot-data:/data" ];
    extraOptions = [
      # The Electron sandbox needs user namespaces, which Docker's default
      # seccomp profile refuses.
      "--security-opt=seccomp=${./openbot-seccomp.json}"
      "--security-opt=no-new-privileges:true"
      "--shm-size=1g" # Chromium's shared memory
      "--stop-timeout=60" # time to stop agents and close the database
      # Keep it from starving Klipper and the rest of the server.
      "--memory=6g"
    ];
  };
}
