{ stdenv, fetchurl }:

let
  version = "2.12";
in
stdenv.mkDerivation {
  pname = "hello";
  inherit version;

  src = fetchurl {
    url = "https://ftp.gnu.org/gnu/hello/hello-${version}.tar.gz";
    sha256 = "1ayhp9v4m4rdhjmnl2bq3cibrbqqkgjbl3s7yk2nhlh8vj3ay16g";
  };

  doCheck = true;
}
