{
  dockerTools,
  cacert,
  @@NAME@@,
  created,
}:

dockerTools.buildLayeredImage {
  name = "@@NAME@@";
  tag = "latest";
  inherit created;
  config = {
    Entrypoint = [ "${@@NAME@@}/bin/@@NAME@@" ];
    Env = [
      "HOST=0.0.0.0"
      "PORT=@@PORT@@"
      "SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt"
    ];
    ExposedPorts."@@PORT@@/tcp" = { };
    User = "65534:65534";
  };
}
