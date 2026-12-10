let pwds: list<string> = (fd -C ($env.PASSWORD_STORE_DIR) -e gpg --format '{.}' | lines)
pass (rofrecently pass ...$pwds)
