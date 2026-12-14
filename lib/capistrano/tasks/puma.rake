# Supervisor manages Puma on Uberspace. Restart the running master after publishing.
namespace :puma do
  desc 'Hot restart Puma using its shared PID file'
  task :restart do
    on roles(:app) do
      within current_path do
        execute :bundle, :exec, :pumactl, '-F', '-', '-P', shared_path.join('tmp/pids/puma.pid'), :restart
      end
    end
  end
end

after 'deploy:finished', 'puma:restart'
