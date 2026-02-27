# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SessionChannel do
  let(:session) { create(:session) }

  it 'subscribes to a session stream' do
    subscribe(session_id: session.id)

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_for(session)
  end

  it 'rejects subscription with invalid session_id' do
    subscribe(session_id: -1)

    expect(subscription).to be_rejected
  end
end
