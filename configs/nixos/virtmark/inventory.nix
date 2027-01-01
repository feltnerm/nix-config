# virtmark: the test VM. It declares no users; cloud-init injects the test
# account on first boot.
{ den, ... }:
{
  system = "x86_64-linux";
  includes = [ den.aspects.vm.qemu ];
}
