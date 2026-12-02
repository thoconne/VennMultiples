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

### Pairwise Venn Diagrams

VennMultiples automatically generates pairwise comparisons
across all groups in an uploaded dataset.

![Pairwise Venn Diagrams](images/Pairwise_set.png)

### Triple Venn Diagrams

Users can switch to three-group comparisons to explore
more complex relationships among datasets.

![Triple Venn Diagrams](images/Triplet_set.png)

## Installation

The application was developed in R using the Shiny framework.

### Software requirements

- R: https://cran.r-project.org/
- RStudio (recommended): https://posit.co/download/rstudio-desktop/

### Installing required R packages

Download this repository by clicking **Code > Download ZIP** on the GitHub repository page. Extract the downloaded files into a local directory.

Open `install_packages.R` in RStudio and click **Source** to install all required R packages.

Alternatively, set your R working directory to the application folder and run:

source("install_packages.R")

The installation script automatically identifies and installs any missing packages.

### Launching the application

Open `app.R` in RStudio and click **Run App**.

Alternatively, run the following command from the application directory:

shiny::runApp()

### Testing the application

The application includes a built-in example dataset containing four groups. Select **Use example dataset** in the sidebar to explore the application's features without uploading a CSV file.

Users can switch between pairwise and triple-group comparisons, customize group names and colors, adjust plot appearance, explore shared and unique elements, and export diagrams and overlap tables.

## Example Data

An example dataset is provided to demonstrate the required input data format and the capabilities of the application.

## Citation

If you use this software in your research, please cite this repository and the associated publication when available.

## License

See the LICENSE file for software licensing information.

## Contact

For questions, suggestions or bug reports, please use the Issues section of this GitHub repository.
