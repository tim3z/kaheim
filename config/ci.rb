CI.run 'Kaheim CI', 'Running security checks and Rails tests' do
  step 'Gem audit', 'bundle exec bundler-audit check --update'
  step 'Brakeman', 'bundle exec brakeman --quiet --no-pager --exit-on-warn --exit-on-error'
  step 'Rails tests', 'bin/rails test'
  step 'System tests', 'bin/rails test:system'
end
