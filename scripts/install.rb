require 'optparse'
require 'csv'
require 'fileutils'
require 'rbconfig'

def run
  options = ARGV.getopts('', 'dry-run')
  # どこから実行してもリポジトリルート基準で動くようにする
  Dir.chdir(File.expand_path('..', __dir__))
  locations = read_locations('locations.tsv')
  target_paths = find_all_target_path(locations)
  create_symbolic_links(target_paths, options['dry-run'])
  # cdrコマンドの履歴保存先
  FileUtils.mkdir_p("#{Dir.home}/.cache/shell") unless options['dry-run']
  puts 'complete!'
end

# 3列目にOS(mac/linux)があれば、そのOSのときだけ使う。空なら全OS共通
def read_locations(path)
  CSV.read(path, col_sep: "\t", headers: false).select { |row| row[2].nil? || row[2] == current_os }
end

def current_os
  case RbConfig::CONFIG['host_os']
  when /darwin/ then 'mac'
  when /linux/ then 'linux'
  else abort "未対応のOS: #{RbConfig::CONFIG['host_os']}"
  end
end

# @return [Array[Hash]]
def find_all_target_path(locations)
  home_paths + all_location_paths(locations)
end

# home以下の場合にはそのままhome以下に移動
def home_paths
  pwd = Dir.pwd
  home_dir = Dir.home
  Dir.glob('home/**/*', File::FNM_DOTMATCH).select { |path| File.file?(path) }.map do |path|
    {
      src: "#{pwd}/#{path}",
      dest: "#{home_dir}#{path.delete_prefix('home')}"
    }
  end
end

# locationsに記載されている場合にはhome以下の指定したパスに移動
def all_location_paths(locations)
  locations.flat_map { |row| location_paths(row) }
end

def location_paths(row)
  pwd = Dir.pwd
  home_dir = Dir.home
  Dir.glob("#{row[0]}/**/*", File::FNM_DOTMATCH).select { |path| File.file?(path) }.map do |path|
    {
      src: "#{pwd}/#{path}",
      dest: "#{home_dir}/#{path.sub(row[0], row[1])}"
    }
  end
end

def create_symbolic_links(target_paths, dry_run)
  target_paths.each do |target_path|
    result = link(target_path[:src], target_path[:dest], dry_run)
    puts result
  end
end

def link(src_path, dest_path, dry_run)
  # 壊れたリンクもFile.exist?ではfalseになるのでsymlink?で先に判定する
  if File.symlink?(dest_path)
    current = File.readlink(dest_path)
    return "Using #{dest_path}" if current == src_path

    return "Skip #{dest_path} (別の場所へのリンク: #{current})"
  end
  return "Skip #{dest_path} (ファイルが既に存在するためリンクしていない)" if File.exist?(dest_path)

  return "(dry-run) link from: #{src_path} to: #{dest_path}" if dry_run

  FileUtils.mkdir_p(File.dirname(dest_path))
  succeed = system('ln', '-s', src_path, dest_path) # spaceをescapeさせるために分割
  succeed ? "Link #{dest_path}" : "Link Failed #{dest_path}"
end

run
