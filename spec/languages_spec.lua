SILE = require("core.sile")

describe("Language module", function ()
   it("should set env locale", function ()
      SILE.call("language", { main = "tr" })
      local syslang = os.getenv("LANG")
      assert.is.equal("tr", syslang)
   end)

   describe("Javanese", function ()
      local formNnode

      after_each(function ()
         if formNnode then
            formNnode:revert()
         end
      end)

      it("should retain the last glyph of a syllable at the end of the run", function ()
         SILE.input.backend = "debug"
         SILE.init()
         formNnode = stub(SILE.shaper, "formNnode", function (_, _, text)
            return { is_nnode = true, text = text }
         end)
         SILE.languageSupport.loadLanguage("jv")
         local nodeMaker = SILE.nodeMakers.jv({ language = "jv", direction = "LTR" })
         local items = {
            { text = "ꦧ", index = 0 },
            { text = "ꦠ", index = 3 },
            { text = "ꦶ", index = 6 },
         }
         local tokens = {}
         for node in nodeMaker:iterator(items) do
            if node.is_nnode then
               tokens[#tokens + 1] = node.text
            end
         end
         assert.same({ "ꦧ", "ꦠꦶ" }, tokens)
      end)
   end)

   describe("Norwegian", function ()
      local hyphenate = SILE.showHyphenationPoints

      SILE.call("language", { main = "no" })

      it("should hyphenate", function ()
         assert.is.equal("Nor-we-gi-an", hyphenate("Norwegian", "no"))
         assert.is.equal("atten-de", hyphenate("attende", "no"))
      end)

      it("should have localizations", function ()
         local hello = fluent:get_message("hello")({ name = "Busted" })
         assert.is.equal("Hei <em>Busted</em>!", hello)
      end)

      describe("Norwegian Bokmål", function ()
         SILE.call("language", { main = "nb" })

         it("should hyphenate", function ()
            assert.is.equal("Nor-we-gi-an", hyphenate("Norwegian", "nb"))
            assert.is.equal("atten-de", hyphenate("attende", "nb"))
         end)

         it("should have localizations", function ()
            local hello = fluent:get_message("hello")({ name = "Busted" })
            assert.is.equal("Hei <em>Busted</em>!", hello)
         end)
      end)

      describe("Norwegian Nynorsk", function ()
         SILE.call("language", { main = "nn" })

         it("should hyphenate", function ()
            assert.is.equal("Nor-we-gi-an", hyphenate("Norwegian", "nn"))
            assert.is.equal("att-en-de", hyphenate("attende", "nn"))
         end)

         it("should have localizations", function ()
            local hello = fluent:get_message("hello")({ name = "Busted" })
            assert.is.equal("Hei <em>Busted</em>!", hello)
         end)
      end)
   end)
end)
