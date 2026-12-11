# Restores the taint API Ruby removed in 3.2+, needed by the old Liquid
# version pinned by the `github-pages` gem. Loaded via RUBYOPT in serve.sh
# for local dev only — GitHub's own Pages build never sees this file.
unless String.method_defined?(:tainted?)
  class Object
    def tainted?
      false
    end

    def untaint
      self
    end

    def taint
      self
    end
  end
end
