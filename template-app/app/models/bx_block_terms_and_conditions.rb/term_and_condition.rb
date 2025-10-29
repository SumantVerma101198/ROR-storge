# module BxBlockTermsAndConditions
#   class TermsAndCondition < ApplicationRecord
#     self.table_name = :bx_block_terms_and_conditions_terms_and_conditions
#     validates :description, presence: true
#     before_validation :restrict_multi_data_creation, on: :create

#     private

#     def restrict_multi_data_creation
#       data = TermAndCondition.all.count
#       if data.to_i >= 1
#         return errors.add(:description, 'You are not allow to create multiple term and conditions')
#       end
#     end
#   end
# end