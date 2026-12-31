# snapshot: print_milestone() in each format

    Code
      print_milestone(53)
    Output
      [1701] 1st contour map?
      Authors: Edmond Halley
      
      Contour maps showing curves of equal value (an isogonic map, lines of equal magnetic declination for the world, possibly the first contour map of a data-based variable)
      
      Location: London, England, UK
      Keywords: contour map, isogonic
      Subjects: Physical
      Aspects: Statistics & Graphics
      
      Media:
        - [link] National maritime museum, Halley magnetic chart
        - [image] Halley isogonic map
        - [link] Halley biography
        - [link] Geomagnetism: early concept of the North Magnetic Pole - The concept of the North Magnetic Pole arose from the desire of early European navigators to explain the directional properties of the compass. Chines used compass at least as early as the 1st century and it was imported to Europe in the 12th century.
      
      References:
        - Halley, Edmund. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author
        - Thrower, N. J. W. (Ed.). (1981). _The Three Voyages of Edmond Halley in the Paramore 1698 - 1701_. London: Hakluyt Society. [2nd series, vol 156-157 (2 vols)] 

---

    Code
      print_milestone(53, result = "md")
    Output
      ## [1701] 1st contour map?
      **Authors:** Edmond Halley
      
      Contour maps showing curves of equal value (an isogonic map, lines of equal magnetic declination for the world, possibly the first contour map of a data-based variable)
      
      **Location:** London, England, UK
      
      **Keywords:** contour map, isogonic
      
      **Subjects:** Physical
      
      **Aspects:** Statistics & Graphics
      
      ### Media
      - **National maritime museum, Halley magnetic chart**
      - **Halley isogonic map**
      - **Halley biography**
      - **Geomagnetism: early concept of the North Magnetic Pole** - The concept of the North Magnetic Pole arose from the desire of early European navigators to explain the directional properties of the compass. Chines used compass at least as early as the 1st century and it was imported to Europe in the 12th century.
      
      ### References
      - **Halley, Edmund**. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author
      - **Thrower, N. J. W. (Ed.)**. (1981). *The Three Voyages of Edmond Halley in the Paramore 1698 - 1701*. London: Hakluyt Society. [2nd series, vol 156-157 (2 vols)] 

---

    Code
      print_milestone(53, result = "html")
    Output
      <div id="milestone-53">
        <div class="milestone-header">
          <span class="date">1701</span> <span class="authors">Edmond Halley</span> <span class="tag">1st contour map?</span>
        </div>
        <div class="milestone-detail">
          <p>Contour maps showing curves of equal value (an isogonic map, lines of equal magnetic declination for the world, possibly the first contour map of a data-based variable)</p>
          <p><strong>Location:</strong> London, England, UK</p>
          <p><strong>Keywords:</strong> contour map, isogonic</p>
          <p><strong>Subjects:</strong> Physical</p>
          <p><strong>Aspects:</strong> Statistics &amp; Graphics</p>
          <div class="media">
            <h3>Media</h3>
            <p><a href="http://www.nmm.ac.uk/collections/explore/object.cfm?ID=G201%3A1%2F1">National maritime museum, Halley magnetic chart</a>
      </p>
            <p><a href="http://datavis.ca/milestones/uploads/images/palsky/halley-map.jpg">Halley isogonic map</a>
      </p>
            <p><a href="http://galileo.rice.edu/Catalog/NewFiles/halley.html">Halley biography</a>
      </p>
            <p><a href="http://gsc.nrcan.gc.ca/geomag/nmp/early_nmp_e.php">Geomagnetism: early concept of the North Magnetic Pole</a>
       - The concept of the North Magnetic Pole arose from the desire of early European navigators to explain the directional properties of the compass. Chines used compass at least as early as the 1st century and it was imported to Europe in the 12th century.
      </p>
          </div>
          <div class="references">
            <p><strong>References:</strong></p>
            <ul>
              <li><strong>Halley, Edmund</strong>. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author</li>
              <li><strong>Thrower, N. J. W. (Ed.)</strong>. (1981). <em>The Three Voyages of Edmond Halley in the Paramore 1698 - 1701</em>. London: Hakluyt Society. [2nd series, vol 156-157 (2 vols)]</li>
            </ul>
          </div>
        </div>
      </div> 

---

    Code
      print_milestone(53, result = "cli")
    Message
      
      -- [1701] 1st contour map? -----------------------------------------------------
      Authors: Edmond Halley
      
      Contour maps showing curves of equal value (an isogonic map, lines of equal
      magnetic declination for the world, possibly the first contour map of a
      data-based variable)
      
      Location: London, England, UK
      Keywords: contour map, isogonic
      Subjects: Physical
      Aspects: Statistics & Graphics
      
      
      -- Media --
      
      * National maritime museum, Halley magnetic chart
      (<http://www.nmm.ac.uk/collections/explore/object.cfm?ID=G201%3A1%2F1>) [link]
      * Halley isogonic map
      (<http://datavis.ca/milestones/uploads/images/palsky/halley-map.jpg>) [image]
      * Halley biography (<http://galileo.rice.edu/Catalog/NewFiles/halley.html>)
      [link]
      * Geomagnetism: early concept of the North Magnetic Pole
      (<http://gsc.nrcan.gc.ca/geomag/nmp/early_nmp_e.php>) [link] - The concept of
      the North Magnetic Pole arose from the desire of early European navigators to
      explain the directional properties of the compass. Chines used compass at least
      as early as the 1st century and it was imported to Europe in the 12th century.
      
      
      -- References --
      
        * Halley, Edmund. (1701). "The Description and Uses of a New, and Correct
        Sea-Chart of the Whole World, Shewing Variations of the Compass". London:
        Author
        * Thrower, N. J. W. (Ed.). (1981). The Three Voyages of Edmond Halley in the
        Paramore 1698 - 1701. London: Hakluyt Society. [2nd series, vol 156-157 (2
        vols)]

# snapshot: print_author(), print_reference(), epochs

    Code
      print_author(halley_aid())
    Output
      Edmond Halley; born: Haggerston, Shoreditch, England (1656-11-08); died: Greenwich, England (1742-01-14) 

---

    Code
      print_reference(290, bibtex = TRUE)
    Output
      @article{Halley:1701,
        author = {Halley, Edmund},
        title = {The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass},
        year = {1701},
        publisher = {Author},
        address = {London}
      } 

---

    Code
      print(define_epochs())
    Output
      Milestone Epochs
      Number of epochs: 8
      Time range: 1500 to 2000
      
       1 1500-1600: Early maps & diagrams
       2 1600-1700: Measurement & theory
       3 1700-1800: New graphic forms
       4 1800-1850: Modern age
       5 1850-1900: Golden Age
       6 1900-1950: Dark age
       7 1950-1975: Re-birth
       8 1975-2000: Hi-Dim Vis

