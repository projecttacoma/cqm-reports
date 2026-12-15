require_relative '../../test_helper'
require 'cqm/models'

module QRDA
  module Cat1
    class DiagnosisTest < Minitest::Test
      def test_diagnosis_without_prevalence_period
        document = render_diagnosis(effectiveTime: nil, prevalencePeriod: nil, status: nil)

        assert_equal 2, document.xpath('//effectiveTime/low[@nullFlavor="NI"]').length
        assert_equal %w[active active], document.xpath('//statusCode').map { |node| node['code'] }
      end

      def test_diagnosis_with_active_prevalence_period
        document = render_diagnosis(
          effectiveTime: nil,
          prevalencePeriod: { 'low' => '2024-01-01T00:00:00Z', 'high' => nil },
          status: nil
        )

        assert_equal 2, document.xpath('//effectiveTime/low[@value="20240101000000"]').length
        assert_equal %w[active active], document.xpath('//statusCode').map { |node| node['code'] }
      end

      def test_diagnosis_with_completed_prevalence_period
        document = render_diagnosis(
          effectiveTime: nil,
          prevalencePeriod: {
            'low' => '2024-01-01T00:00:00Z',
            'high' => '2024-02-01T00:00:00Z'
          },
          status: nil
        )

        assert_equal 2, document.xpath('//effectiveTime/high[@value="20240201000000"]').length
        assert_equal %w[completed completed], document.xpath('//statusCode').map { |node| node['code'] }
      end

      def test_diagnosis_preserves_explicit_status
        document = render_diagnosis(effectiveTime: nil, prevalencePeriod: nil, status: 'completed')

        assert_equal %w[completed completed], document.xpath('//statusCode').map { |node| node['code'] }
      end

      private

      def render_diagnosis(attributes)
        renderer = Qrda1R5.new(CQM::Patient.new, nil)
        context = { dataElementCodes: [] }.merge(attributes).transform_keys(&:to_s)
        Nokogiri::XML(renderer.render(renderer.partial('qrda_templates/diagnosis'), context))
      end
    end
  end
end
