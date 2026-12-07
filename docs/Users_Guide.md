# VennMultiples User Guide

## Table of Contents

1. [Introduction](#1-introduction)
2. [Installation and Launching the Application](#2-installation-and-launching-the-application)
3. [Preparing and Loading Input Data](#3-preparing-and-loading-input-data)
4. [Customizing Visualizations](#4-customizing-visualizations)
5. [Exploring Specific Group Overlaps and Overall Summary](#5-exploring-specific-group-overlaps-and-overall-summary)
6. [Exporting Data and Figures](#6-exporting-data-and-figures)
7. [Example Datasets](#7-example-datasets)
8. [Limitations](#8-limitations)

## 1. Introduction

VennMultiples is an interactive R Shiny application designed to facilitate the visualization and exploration of relationships among multiple sets of data using small multiples of pairwise and triplet Venn diagrams.

This User Guide provides detailed instructions for preparing input data, generating and customizing visualizations, exploring overlapping and unique elements, and exporting results.

## 2. Installation and Launching the Application

Complete installation instructions, including software requirements and R package dependencies, are provided in the [Installation section of the VennMultiples README](../README.md#installation).

Once the required packages have been installed, launch VennMultiples from R or RStudio by setting the working directory to the VennMultiples folder and running:

```r
shiny::runApp()
```

The application will open in a browser window or the RStudio Viewer. Users can begin exploring the software using the built-in example dataset or upload their own CSV file.

## 3. Preparing and Loading Input Data

VennMultiples accepts CSV files containing one column for each group of data to be compared. The first row should contain the group names, and subsequent rows should contain the individual item identifiers.

The user interface has five control sections, as shown in Figure 1. The **DATA** section includes an **Upload CSV file** box where users can browse for and upload files. The built-in example dataset can be loaded by selecting the checkbox below the upload box. Several additional datasets are included in the [example_data directory](../example_data/).

The second section, **RENAME GROUPS**, allows users to change the names of individual groups to clarify the comparisons.

![VennMultiples input and data loading interface](../images/Venn_multiples_side_bar_options.png)

**Figure 1. VennMultiples user interface.** Controls for loading input data, renaming groups, customizing visualizations, and exporting results.

Once the data are loaded, the set of pairwise or triplet comparisons is displayed (Figure 2).

![Pairwise and triplet VennMultiples visualizations](../images/Pairwise_and_Triplet_Figure.png)

**Figure 2. VennMultiples visualizations.** Small multiples of pairwise and triplet Venn diagrams illustrating relationships among groups.

Note that the triplet comparisons use ellipses rather than circles, allowing for a clearer representation of the overlapping regions and their associated values.

## 4. Customizing Visualizations

The **GROUP COLORS** section of the interface allows users to change the colors assigned to each group. The **PLOT CONTROLS** section allows users to switch between pairwise and triplet representations of the data. The transparency of the shapes and the label font size can also be adjusted. The areas of the circles and ellipses in the diagrams are proportional to the number of elements in each shape.  The Area scaling option allows for all of the individual diagrams to be set to a commons scale or each can be independent. A toggle allows users to show or hide the group totals in each tile.

## 5. Exploring Specific Group Overlaps and Overall Summary

Below the figure display is the section titled **Explore a Comparison — see the actual items**. In this section, users can select two or three specific groups and then click the **Show Items** button. This displays a table identifying the elements unique to individual groups and those shared among groups.

Below the specific comparison section is the **SUMMARY TABLE – ALL OVERLAPS**, which displays the overlap data for all possible pairwise and triplet comparisons (Figure 3).

![Specific comparison and summary tables](../images/Comparison_and_Summary_Table.png)

**Figure 3. Exploration and summary of group overlaps.** Tables for examining individual elements associated with selected comparisons and summarizing overlaps across groups.

## 6. Exporting Data and Figures

The fifth section of the user interface allows users to download the full VennMultiples figure as a PNG file.

The summary table can be downloaded by selecting **Download Overlap Table**, and the table for a specific comparison can be downloaded by selecting **Download Explore-a-Pair**.

Individual plots within the small multiples visualization can be selected and downloaded separately in PNG or SVG format using the **DOWNLOAD INDIVIDUAL PLOT** section.

## 7. Example Datasets

The [example_data directory](../example_data/) contains four additional datasets, which are described in the [Example Datasets section of the README](../README.md#example-datasets).

## 8. Limitations

The current implementation of VennMultiples supports a maximum of six groups. Future versions may expand this limit.

The small multiples approach does not directly identify elements shared among more than three groups simultaneously. For analyses requiring higher-order intersections, we recommend using an UpSet plot.

A comparison of the features and utility of UpSet plots and the VennMultiples approach is provided in the associated manuscript (XXXXXXXXXXXXX).
