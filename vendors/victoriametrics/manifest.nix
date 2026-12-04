{ lib, ... }:
{
  title = "VictoriaMetrics";
  description = "Open Source & Enterprise Observability Solutions for Simple, Reliable, Efficient Monitoring";
  channels = {
    live = {
      name = "victoriametrics";
      public = true;
    };
    dev = {
      name = "victoriametrics-bb1fdaa1.dev";
    };
  };
  categories = [
    "linux"
    "observability"
  ];
  tagz = [
    "victoriametrics"
    "metrics"
    "monitoring"
  ];
  createdAt = "2026-04-29";
  updatedAt = "2026-05-08";
  cover = lib.hashedCover ./cover.svg;
  tutorials = {
    victoriametrics-getting-started-kubernetes = { };
  };
  playgrounds = {
    victoriametrics = { };
    victoriametrics-cluster = { };
    victoriametrics-kubernetes = { };
  };
  courses = {
    observability-101 = { };
  };
}
