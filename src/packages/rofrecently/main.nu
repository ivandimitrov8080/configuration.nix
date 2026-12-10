def main [name: string, ...options: string] {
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
