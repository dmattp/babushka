module Babushka
  class SystemDetector
    def self.profile_for_host
      (detect_using_uname || UnknownSystem).new
    end

    private

    def self.detect_using_uname
      case ShellHelpers.shell('uname -s')
      when 'Darwin';    OSXSystemProfile
      when 'DragonFly'; DragonFlySystemProfile
      when 'FreeBSD';   FreeBSDSystemProfile
      when 'Linux';     detect_using_release_file || LinuxSystemProfile
      end
    end

    def self.detect_using_release_file
      if File.exist?('/etc/debian_version')
        detect_debian_derivative
      elsif File.exist?('/etc/arch-release')
        ArchSystemProfile
      elsif File.exist?('/etc/fedora-release')
        FedoraSystemProfile
      elsif File.exist?('/etc/centos-release')
        CentOSSystemProfile
      elsif File.exist?('/etc/redhat-release')
        RedhatSystemProfile
      elsif File.exist?('/etc/SuSE-release')
        SuseSystemProfile
      end
    end

    def self.detect_debian_derivative
      if File.exist?('/etc/lsb-release') && File.read('/etc/lsb-release')[/ubuntu/i]
        UbuntuSystemProfile
      elsif File.exist?('/etc/os-release') && File.read('/etc/os-release')[/ID=raspbian/]
        RaspbianSystemProfile
      else
        DebianSystemProfile
      end
    end

  end
end
