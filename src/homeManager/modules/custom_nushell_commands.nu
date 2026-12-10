def l [...args] {
  ls -al | select name type readonly mode num_links inode user group size created accessed modified | sort-by name | sort-by type
}

def rofrecently [name: string, ...options: list<string>] {
    let db = $"($env.XDG_CACHE_HOME)/frecently/($name).db"
    if not ($db | path exists) {
        mkdir (dirname $db)
        frecently bump $db ($options | first)
    }
    let fr_options = $options | to text | frecently view $db --augment
    let selection = $fr_options | rofi -dmenu -p $name
    frecently bump $db $selection
    return $selection
}

def askpass [] {
  let pwds: list<string> = (fd -C ($env.PASSWORD_STORE_DIR) -e gpg --format '{.}')
  pass (rofrecently pass ...$pwds)
}
