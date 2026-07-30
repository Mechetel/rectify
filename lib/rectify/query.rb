module Rectify
  class Query
    include Enumerable

    # Memoizes whatever #query returns, so subclasses get caching for free
    # just by overriding #query as normal - no need to call a separate
    # "cached" method themselves.
    module Caching
      def query
        return @query if defined?(@query)

        @query = super
      end
    end

    def self.inherited(subclass)
      super
      subclass.prepend(Caching)
    end

    def self.merge(*queries)
      queries.reduce(NullQuery.new) { |a, e| a.merge(e) }
    end

    def initialize(scope = nil)
      @scope = scope
    end

    def query
      @scope
    end

    def |(other)
      if relation? && other.relation?
        Rectify::Query.new(query.merge(other.query))
      elsif eager? && other.eager?
        Rectify::Query.new(query | other.query)
      else
        raise UnableToComposeQueries.new(self, other)
      end
    end

    alias merge |

    def count
      query.count
    end

    def first
      query.first
    end

    def each(&block)
      query.each(&block)
    end

    def exists?
      return query.exists? if relation?

      query.present?
    end

    def none?
      !exists?
    end

    def to_a
      query.to_a
    end

    alias to_ary to_a

    def relation?
      query.is_a?(ActiveRecord::Relation)
    end

    def eager?
      query.is_a?(Array)
    end
  end
end
