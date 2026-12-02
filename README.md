# VennMultiples
An interactive R Shiny application for generating simplifed Venn diagrams for scientific data visualization.

## Overview

VennMultiples is an interactive R Shiny application designed to facilitate the visualization and comparison of overlapping datasets using Venn diagrams. When comparing more than three overlapping datasets, the standard Venn diagram can be highly complicated and difficult to interpret. VennMultiples takes advantage of the graphical principle of small multiples to generate ordered sets of Venn diagrams composed of 2 to 3 circles.  The layout makes it easy to find the overlap between specific datasets without having to extract the information from multiple overlapping segments of a complex figure. Sets of all pairwise or triple Venn diagrams can be selected. 
The graphical user interface allows easy upload of data and customization of plot colors, circle sizes and labels. Summary tables of the unique and overlapping elements from specific comparisons can be viewed and downloaded as csv files.  

## Features

- Simple upload of datasets as csv files
- Compare up to 6 groups
- Customizable naming, colors and labeling of figures
- Circle sizes are proportional to the number of elements in the group
- Option to show full sets of pairwise or triple Venn diagrams
- Interactive identification of shared and unique dataset elements and simple download of summary tables
- User-friendly graphical interface

## Installation

To run the application locally, users will need to install R and the required R packages. RStudio is recommended.

- R: https://cran.r-project.org/
- RStudio: https://posit.co/download/rstudio-desktop/

## Running the Application

Download the repository by selecting Code > Download ZIP on the GitHub repository page.

Extract the downloaded files, open app.R in RStudio, and click Run App.

## Example Data

An example dataset is provided to demonstrate the required input data format and the capabilities of the application.

## Citation

If you use this software in your research, please cite this repository and the associated publication when available.

## License

See the LICENSE file for software licensing information.

## Contact

For questions, suggestions or bug reports, please use the Issues section of this GitHub repository.
