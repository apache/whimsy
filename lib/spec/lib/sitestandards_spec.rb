# encoding: utf-8
# frozen_string_literal: true

#  Licensed to the Apache Software Foundation (ASF) under one or more
#  contributor license agreements.  See the NOTICE file distributed with
#  this work for additional information regarding copyright ownership.
#  The ASF licenses this file to You under the Apache License, Version 2.0
#  (the "License"); you may not use this file except in compliance with
#  the License.  You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
#  Unless required by applicable law or agreed to in writing, software
#  distributed under the License is distributed on an "AS IS" BASIS,
#  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#  See the License for the specific language governing permissions and
#  limitations under the License.

require 'spec_helper'
require 'whimsy/sitestandards'

describe SiteStandards do
  describe 'trademark text capture' do
    notice = 'Apache, ActiveMQ and the Apache leaf logo are trademarks of The Apache Software Foundation.'
    copyright = 'Copyright © 2025, The Apache Software Foundation.'
    valid = SiteStandards::COMMON_CHECKS['trademarks'][SiteStandards::CHECK_VALIDATE]

    it 'preserves a trademark attribution before a copyright notice' do
      captured = SiteStandards.trademark_text("#{notice} #{copyright} Licensed under Apache License 2.0.")
      expect(captured).to start_with(notice)
      expect(captured).to match(valid)
      expect(captured).not_to include(copyright)
    end

    it 'preserves a trademark attribution after a copyright notice' do
      expect(SiteStandards.trademark_text("#{copyright} #{notice}")).to eq(notice)
    end

    it 'preserves a trademark attribution without a copyright notice' do
      expect(SiteStandards.trademark_text(notice)).to eq(notice)
    end

    it 'keeps an OpenOffice registered attribution after a footer navigation match' do
      registered = 'Apache, OpenOffice, OpenOffice.org and the seagull logo are registered trademarks of The Apache Software Foundation.'
      navigation = 'governance · trademarks · sponsorship'
      expect(SiteStandards.trademark_text("#{copyright} #{registered}", navigation)).to eq(registered)
    end

    it 'preserves the Solr attributions and ignores a later unrelated trademark link' do
      solr = 'Apache and the Apache logo are trademarks of The Apache Software Foundation. ' \
             'Apache Lucene, Apache Solr and their respective logos are trademarks of the Apache Software Foundation.'
      captured = SiteStandards.trademark_text("#{solr} #{copyright}")
      expect(captured).to eq(solr)
      expect(SiteStandards.trademark_text('All non-Apache logos are the trademarks of their respective owners.', captured)).to eq(solr)
    end

    it 'keeps a registered attribution when the preceding copyright names another owner' do
      registered = 'Apache and the Apache leaf logo are registered trademarks of the Apache Software Foundation.'
      expect(SiteStandards.trademark_text("Copyright 2025 Example Inc. #{registered}")).to include(registered)
    end

    it 'recognizes a combined trademarks or registered trademarks attribution' do
      combined = 'Apache and the Apache leaf logo are trademarks or registered trademarks of The Apache Software Foundation.'
      captured = SiteStandards.trademark_text("Copyright (c) 2010-2025, The Apache Software Foundation. #{combined}", 'trademarks')
      expect(captured).to eq(combined)
      expect(captured).to match(valid)
    end

    it 'does not validate a copyright notice as a trademark attribution' do
      captured = SiteStandards.trademark_text(copyright)
      expect(captured).to eq('')
      expect(captured).not_to match(valid)
    end

    it 'does not validate an unrelated trademark notice' do
      captured = SiteStandards.trademark_text("O'Reilly's camel is a trademark of O'Reilly Media. #{copyright}")
      expect(captured).not_to match(valid)
    end
  end

  describe 'check for links to a security page' do
    valid = SiteStandards::COMMON_CHECKS['security'][SiteStandards::CHECK_VALIDATE]
    it "should recognize an absolute link to the ASF-wide page" do
      expect("https://www.apache.org/security").to match(valid)
      expect("https://apache.org/security").to match(valid)
      expect("https://www.apache.org/security/").to match(valid)
      expect("https://apache.org/security/").to match(valid)
    end
    it "should recognize an absolute link to a project-specific page" do
      expect("https://ofbiz.apache.org/download.html#security").to match(valid)
      expect("https://cwiki.apache.org/confluence/display/SPAMASSASSIN/SecurityPolicy").to match(valid)
      expect("https://tvm.apache.org/docs/reference/security.html").to match(valid)
      expect("https://zookeeper.apache.org/security.html").to match(valid)
    end
    it "should recognize a relative link to a project-specific page" do
      expect("/security.html").to match(valid)
    end
    it "should reject other links" do
      expect("https://www.apache.org/legal/release-policy.html").not_to match(valid)
      expect("/downloads.html").not_to match(valid)
    end
  end
end
