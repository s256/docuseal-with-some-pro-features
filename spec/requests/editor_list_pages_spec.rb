# frozen_string_literal: true

require 'rails_helper'

# Regression: upstream `select_for_list` scopes omitted `team_id`, which the editor-role
# abilities in lib/ability.rb read on every listed record. List pages raised
# ActiveModel::MissingAttributeError (HTTP 500) for editors while admins were unaffected.
describe 'List pages for editor-role users (team_id in select_for_list)' do
  let(:account) { create(:account) }
  let(:team) { create(:team, account:, name: 'Signing Team') }
  let(:admin) { create(:user, account:, team:) }
  let(:editor) { create(:user, account:, team:, role: User::EDITOR_ROLE) }
  let(:folder) { create(:template_folder, account:, author: admin, team:) }
  let(:template) { create(:template, account:, author: admin, folder:, team:, name: 'Editor Folder Template') }
  let!(:submission) { create(:submission, :with_submitters, template:, created_by_user: admin, team:) }

  before { sign_in(editor) }

  it 'renders the templates dashboard' do
    dashboard_template = create(:template, account:, author: admin, team:, name: 'Editor Dashboard Template')

    get templates_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(dashboard_template.name)
  end

  it 'renders the submissions dashboard' do
    get submissions_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(submission_path(submission))
  end

  it 'renders the archived submissions page' do
    submission.update!(archived_at: Time.current)

    get submissions_archived_index_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(submission_path(submission))
  end

  it 'renders the folder page' do
    get folder_path(folder)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(template.name)
  end

  it 'renders the template page with its submissions' do
    get template_path(template)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(submission_path(submission))
  end
end
